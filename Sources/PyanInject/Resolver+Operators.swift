//
//  Resolver+Operators.swift
//  PyanInject
//
//  Created by Perceval Archimbaud on 31/01/2026.
//

prefix operator <~

public extension Resolver {
	/// Resolves a dependency using type inference.
	///
	/// This operator provides syntactic sugar for dependency resolution. The type is
	/// inferred from the assignment context, eliminating the need to specify it explicitly.
	///
	/// - Parameter resolver: The resolver to resolve from.
	/// - Returns: An instance of the inferred type.
	///
	/// - Precondition: The inferred type must be registered in the container, or a
	///   fatal error will occur.
	///
	/// ## Example
	///
	/// ```swift
	/// let service: NetworkService = <~resolver
	///
	/// // Equivalent to:
	/// let service = resolver.resolve(NetworkService.self)
	/// ```
	static prefix func <~ <T>(_ resolver: Resolver) -> T {
		return resolver.resolve(T.self)
	}
}

prefix operator <+~

public extension Resolver {
	/// Resolves a dependency using factory only, bypassing singletons.
	///
	/// This operator forces resolution through the factory registration, creating a
	/// new instance even if a singleton is registered for the type.
	///
	/// - Parameter resolver: The resolver to resolve from.
	/// - Returns: A new instance of the inferred type from the factory registration.
	///
	/// - Precondition: The inferred type must have a factory registration in the
	///   container, or a fatal error will occur.
	///
	/// ## Example
	///
	/// ```swift
	/// let freshService: NetworkService = <+~resolver
	///
	/// // Equivalent to:
	/// let freshService = resolver.resolve(NetworkService.self, allowSingleton: false)
	/// ```
	static prefix func <+~ <T>(_ resolver: Resolver) -> T {
		return resolver.resolve(T.self, allowSingleton: false)
	}
}
