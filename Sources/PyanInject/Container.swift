//
//  Container.swift
//  PyanInject
//
//  Created by Perceval Archimbaud on 28/01/2026.
//

import Foundation
#if canImport(Observation)
import Observation
#endif

/// A lightweight dependency injection container for managing service registration and resolution.
///
/// `Container` provides a simple and type-safe way to register and resolve dependencies in your application.
/// It supports both factory-based dependencies (new instance per resolution) and singleton dependencies
/// (single shared instance).
///
/// ## Overview
///
/// The container uses Swift's type system to ensure type safety when registering and resolving dependencies.
/// You can register factories that create new instances on each resolution, or singletons that are created
/// once and reused across all resolutions.
///
/// > Warning: The container assumes you are using it as intended: only resolve registered types and
/// only override dependency registrations if you use a `Container` that supports it. _Breaking those
/// rules will cause a **fatal error** and crash your program with a message explaining what happened._
///
/// ### Basic Usage
///
/// ```swift
/// let container = Container()
///     .register(NetworkService.self) { _ in NetworkService() }
///     .registerSingleton(ConfigService.self) { _ in ConfigService() }
///
/// let network = container.resolve(NetworkService.self)
/// let config = container.resolve(ConfigService.self)
/// ```
///
/// ### Dependency Injection
///
/// Factories receive the container as a read-only ``Resolver``, allowing them to resolve their own dependencies:
///
/// ```swift
/// container
///     .registerSingleton(ConfigService.self) { _ in ConfigService() }
///     .register(NetworkService.self) { resolver in
///         let config = resolver.resolve(ConfigService.self)
///         return NetworkService(config: config)
///     }
/// ```
@MainActor
public final class Container {
	/// Controls whether dependencies can be re-registered after initial registration.
	///
	/// When `false` (default), attempting to register a dependency that already exists
	/// will cause a fatal error. When `true`, dependencies can be overridden, which is
	/// useful for testing scenarios.
	///
	/// > Note: Overriding a dependency does not update SwiftUI views that already resolved it.
	public let areDependenciesOverridable: Bool

	private var factories: [ObjectIdentifier: Any] = [:]
	private var singletons: [ObjectIdentifier: SingletonDependency] = [:]

	/// Creates a new dependency injection container.
	///
	/// - Parameter overridableDependencies: Whether dependencies can be re-registered.
	///   Defaults to `false`. Set to `true` in testing scenarios where you need to
	///   override registered dependencies with mocks.
	///
	/// ## Example
	///
	/// ```swift
	/// // Production container - dependencies cannot be overridden
	/// let container = Container()
	///
	/// // Test container - dependencies can be overridden
	/// let testContainer = Container(overridableDependencies: true)
	/// ```
	///
	/// > Warning: When `overridableDependencies` is `false` (default), attempting to register
	/// a dependency that already exists will cause a **fatal error**.
	public init(overridableDependencies: Bool = false) {
		self.areDependenciesOverridable = overridableDependencies
	}

	/// Registers a factory that creates a new instance each time the dependency is resolved.
	///
	/// Use this method when you need a fresh instance of the dependency on each resolution.
	/// The factory closure receives the container as a read-only ``Resolver``, allowing it
	/// to resolve its own dependencies.
	///
	/// - Parameters:
	///   - type: The type to register.
	///   - factory: A closure that creates instances of the type. Receives the container (as a read-only ``Resolver``)
	///     as a parameter to resolve nested dependencies.
	///
	/// - Returns: The container instance for method chaining.
	///
	/// > Warning: If ``areDependenciesOverridable`` is `false`, the type must not
	///   already be registered as a factory, or a **fatal error** will occur.
	///
	/// ## Example
	///
	/// ```swift
	/// container.register(NetworkService.self) { resolver in
	///     let config = resolver.resolve(ConfigService.self)
	///     return NetworkService(config: config)
	/// }
	/// ```
	@discardableResult
	public func register<T>(_ type: T.Type, factory: @escaping @MainActor (Resolver) -> T) -> Self {
		if !areDependenciesOverridable && factories[key(for: T.self)] != nil {
			fatalError("Factory for type `\(T.self)` is already registered in container")
		}

		factories[key(for: T.self)] = factory

		return self
	}

	/// Registers a singleton that is created once and reused across all resolutions.
	///
	/// Use this method when you need a shared instance of the dependency. The singleton
	/// is created lazily on first resolution and cached for subsequent resolutions.
	///
	/// - Parameters:
	///   - type: The type to register.
	///   - factory: A closure that creates the singleton instance. Receives the container (as a read-only ``Resolver``)
	///     as a parameter to resolve nested dependencies. Called only once on first resolution.
	///
	/// - Returns: The container instance for method chaining.
	///
	/// > Warning: If ``areDependenciesOverridable`` is `false`, the type must not
	///   already be registered as a singleton, or a **fatal error** will occur.
	///
	/// ## Example
	///
	/// ```swift
	/// container.registerSingleton(ConfigService.self) { _ in
	///     ConfigService()
	/// }
	/// ```
	@discardableResult
	public func registerSingleton<T>(_ type: T.Type, factory: @escaping @MainActor (Resolver) -> T) -> Self {
		if !areDependenciesOverridable && singletons[key(for: T.self)] != nil {
			fatalError("Singleton for type `\(T.self)` is already registered in container")
		}

		singletons[key(for: T.self)] = .lazy(factory)

		return self
	}

	/// Resolves and returns an instance of the specified type.
	///
	/// The resolution follows this priority order:
	/// 1. The singleton instance, if `allowSingleton` is `true` and a singleton is registered.
	/// 2. A new instance generated by a factory.
	///
	/// - Parameters:
	///   - type: The type to resolve. Uses type inference by default.
	///   - allowSingleton: Whether to allow singleton resolution. When `false`, only
	///     factory registrations are used. Defaults to `true`.
	///
	/// - Returns: An instance of the requested type.
	///
	/// > Warning: A factory or singleton must be registered for the type, or a
	///   **fatal error** will occur.
	///
	/// ## Example
	///
	/// ```swift
	/// // Resolves from singleton or factory
	/// let service = container.resolve(NetworkService.self)
	///
	/// // Using type inference
	/// let service: NetworkService = container.resolve()
	///
	/// // Forces factory resolution even if singleton exists
	/// let freshInstance = container.resolve(NetworkService.self, allowSingleton: false)
	/// ```
	public func resolve<T>(_ type: T.Type = T.self, allowSingleton: Bool = true) -> T {
		let key = key(for: T.self)

		if allowSingleton, let singletonDependency = singletons[key] {
			// 1. Prioritise existing singleton
			if case .ready(let singleton) = singletonDependency, let singleton = singleton as? T {
				return singleton
			}

			// 2. Load lazy singleton if available
			if case .lazy(let factory) = singletonDependency, let factory = factory as? @MainActor (Resolver) -> T {
				let singleton = factory(Resolver(self))
				singletons[key] = .ready(singleton)
				return singleton
			}
		}

		// 3. Fallback to a factory
		if let factory = factories[key] as? @MainActor (Resolver) -> T {
			return factory(Resolver(self))
		}

		// 4. Troubles ahead, we cannot resolve a dependency for this type
		fatalError("No suitable candidate for dependency of type `\(type)`.")
	}
}

// MARK: - Observation

#if canImport(Observation)
/// Lets the container be shared through the SwiftUI environment. Registrations are deliberately not observed:
/// a lazy singleton created on resolution would otherwise invalidate every view using the container.
extension Container: Observable {}
#endif

// MARK: - Private utils

extension Container {
	private func key<T>(for type: T.Type) -> ObjectIdentifier {
		return ObjectIdentifier(type)
	}
}
