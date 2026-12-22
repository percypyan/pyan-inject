# PyanInject

A lightweight, type-safe dependency injection container for Swift.

## Features

- Type-safe dependency registration and resolution
- Factory registration (new instance per resolution)
- Singleton registration (single shared instance)
- Lazy singleton initialization
- Method chaining for registration
- Custom operators for resolution
- Optional dependency overriding

## Requirements

### Platform

- iOS 18.0+
- macOS 15.0+
- macCatalyst 18.0+
- tvOS 18.0+
- watchOS 11.0+
- visionOS 2.0+
- Linux
- Windows

### Toolchain

- Swift 6.2+

## Installation

### Swift Package Manager

Add PyanInject to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/percypyan/pyan-inject.git", .upToNextMinor(from: "0.4.0"))
]
```

## Quick Start

```swift
import PyanInject

// Create a container
let container = Container()
    .registerSingleton(type: ConfigService.self, ConfigService())
    .register(NetworkService.self) { container in
        NetworkService(config: <~container)
    }

// Resolve dependencies
let network = container.resolve(NetworkService.self)
let config: ConfigService = <~container
```

## Documentation

For detailed usage and examples, see the [Getting Started](Sources/PyanInject/PyanInject.docc/GettingStarted.md) guide.

## License

The repository use an MIT licence.

See [LICENSE](LICENSE.md) file for details.
