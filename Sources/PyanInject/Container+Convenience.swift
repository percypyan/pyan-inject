//
//  Container+Convenience.swift
//  PyanInject
//
//  Created by Perceval Archimbaud on 26/02/2026.
//

extension Container {
	/// Registers a factory.
	///
	/// This is a convenience method for registering dependencies that don't need
	/// access to the container. The autoclosure is evaluated on each resolution.
	///
	/// - Parameters:
	///   - type: The type to register. Uses type inference by default.
	///   - factory: An autoclosure that creates instances of the type.
	///
	/// - Returns: The container instance for method chaining.
	///
	/// - Note: Because this uses `@autoclosure`, the expression is evaluated each time
	///   the dependency is resolved, creating new instances.
	///
	/// ## Example
	///
	/// ```swift
	/// container.register(type: NetworkService.self, NetworkService())
	///
	/// // With type inference
	/// container.register(UserDefaults())
	/// ```
	@discardableResult
	public func register<T>(type: T.Type = T.self, _ factory: @autoclosure @escaping () -> T) -> Self {
		return register(type, factory: { _ in factory() })
	}

	/// Registers a singleton.
	///
	/// This is a convenience method for registering singleton dependencies that don't
	/// need access to the container. The autoclosure is evaluated only once on first
	/// resolution, and the result is cached.
	///
	/// - Parameters:
	///   - type: The type to register. Uses type inference by default.
	///   - factory: An autoclosure that creates the singleton instance.
	///
	/// - Returns: The container instance for method chaining.
	///
	/// - Note: The autoclosure is evaluated lazily on first resolution, not at
	///   registration time.
	///
	/// ## Example
	///
	/// ```swift
	/// container.registerSingleton(type: ConfigService.self, ConfigService())
	///
	/// // With type inference
	/// container.registerSingleton(UserDefaults.standard)
	/// ```
	@discardableResult
	public func registerSingleton<T>(type: T.Type = T.self, _ factory: @autoclosure @escaping () -> T) -> Self {
		return registerSingleton(type, factory: { _ in factory() })
	}
}
