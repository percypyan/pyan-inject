# Getting Started

How to register and resolve dependencies with PyanInject.

## Overview

This guide shows the basic usage of PyanInject's container.

## Isolation

Both ``Container`` and ``Resolver`` are `MainActor` isolated. You can still resolve dependencies from other isolation
contexts (or nonisolated contexts) in an asynchronous fashion, as long as the resolved type is `Sendable`: the resolved
instance leaves the main actor.

```swift
// nonisolated context: `MyService` must be `Sendable`
let service = await container.resolve(MyService.self)
```

Factories always run on the main actor, wherever they are registered from. Keep the initializers they call light. When
one has heavy work to do, or is isolated to another actor, register a `Task` that creates the instance:

```swift
container.registerSingleton(Task<DatabaseService, Never>.self) { _ in
    // Add `await` when the initializer is isolated to another actor
    Task { @concurrent in DatabaseService() }
}

// `DatabaseService` must be `Sendable`
let database = await container.resolve(Task<DatabaseService, Never>.self).value
```

## Creating a Container

Create a ``Container`` instance:

```swift
let container = Container()
```

You can also allow dependency override:

```swift
let container = Container(overridableDependencies: true)
```

_See **Dependency Override** section below._

## Registering Dependencies

### Factory Registration

Register a factory that creates new instances:

```swift
container.register(NetworkService.self) { _ in
    NetworkService()
}

let service1 = container.resolve(NetworkService.self)
let service2 = container.resolve(NetworkService.self)
// service1 and service2 are different instances
```

Using autoclosure convenience:

```swift
container.register(type: NetworkService.self, ProductionService())

// Or, with type inference
container.register(ProductionService() as NetworkService)
```

### Singleton Registration

Register a singleton that is created once and reused:

```swift
container.registerSingleton(DatabaseService.self) { _ in
    DatabaseService()
}

let db1 = container.resolve(DatabaseService.self)
let db2 = container.resolve(DatabaseService.self)
// db1 and db2 are the same instance
```

Using autoclosure convenience:

```swift
container.registerSingleton(type: DatabaseService.self, DatabaseService())

// Or, with type inference
container.registerSingleton(DatabaseService())
```

## Resolving Dependencies

Resolve dependencies by type:

```swift
let service = container.resolve(NetworkService.self)

// Or with type inference
let service: NetworkService = container.resolve()

// With convenience operator
let service: NetworkService = <~container
```

Requiring a new instance (useful when the same type is registered as both singleton and factory):

```swift
let fresh = container.resolve(NetworkService.self, allowSingleton: false)

// Or with type inference
let fresh: NetworkService = container.resolve(allowSingleton: false)

// With convenience operator
let fresh: NetworkService = <+~container
```

> Warning: Trying to resolve a not registered dependency will cause a **fatal error**.

### Using a Resolver

The ``Resolver`` class allows you to pass a ``Container`` with a **read-only** access level. This is
how registration factories receive the container.

It comes with all the same conveniences (defaults and operators).

```swift
let container = Container()
container.registerSingleton(NetworkService.self) { resolver in
	// Would be impossible to do:
	// resolver.registerSingleton(type: OtherService.self, OtherService())
	NetworkService(other: <~resolver)
}
```

To create a resolver simply pass a container at initialization:

```swift
let container = Container()
let resolver = Resolver(container) // Read-only
```

## Dependency Injection

Factories can resolve other dependencies:

```swift
container
    .registerSingleton(ConfigService()) // Autoclosure convenience
    .register(NetworkService.self) { resolver in
        return NetworkService(config: <~resolver) // Convenience operator `<~` using type inference
    }
```

## Resolution Priority

When both factory and singleton exist for a type, singleton is returned by default. Use `allowSingleton: false` to force factory resolution:

```swift
let singleton = container.resolve(NetworkService.self)
let factory = container.resolve(NetworkService.self, allowSingleton: false)
```

## Generic Types

Register and resolve generic types:

```swift
container.registerSingleton(Optional<NetworkService>.self) { _ in NetworkService() }
container.register([String].self) { _ in ["Config", "Option"] }

let service = container.resolve(Optional<NetworkService>.self)
let array = container.resolve([String].self)

// Equivalent to:
let service: NetworkService? = <~container
let array: [String] = <~container
```

## Dependency Override

For preview or test purpose, allowing the override of an already registered type can be useful.

Override registered dependencies when `overridableDependencies` is enabled:

```swift
let container = Container(overridableDependencies: true)
	.registerSingleton(type: NetworkService.self, ProductionService())

let service: NetworkService = <~container // returns a ProductionService as NetworkService

// Without `overridableDependencies` set to `true`, this line would cause fatal error.
container
	.registerSingleton(type: NetworkService.self, MockService())

let overriddenService: NetworkService = <~container // returns a MockService as NetworkService
```

> Warning: Without `overridableDependencies` set to `true`, the override would cause a **fatal error**.

## SwiftUI Observation

``Container`` is `Observable` so that it can be shared through the SwiftUI environment, but its registrations are not
observed: registering, overriding or resolving a dependency never updates a view. A view that already resolved a
dependency keeps showing the previous one until something else updates it.
