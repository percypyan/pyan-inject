# ``PyanInject``

A lightweight, type-safe dependency injection container for Swift.

## Overview

PyanInject provides a simple container for registering and resolving dependencies using Swift's type system.

### Features

- Type-safe dependency registration and resolution
- Factory registration (new instance per resolution)
- Singleton registration (single shared instance)
- Lazy singleton initialization
- Method chaining for registration
- Custom operators for resolution
- Optional dependency overriding

### Basic Example

```swift
let container = Container()
    .registerSingleton(ConfigService.self) { _ in ConfigService() }
    .register(NetworkService.self) { resolver in
        NetworkService(config: <~resolver)
    }

let network = container.resolve(NetworkService.self)
let config = container.resolve(ConfigService.self)
```
