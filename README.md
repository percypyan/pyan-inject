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

- iOS 17.0+
- macOS 14.0+
- macCatalyst 17.0+
- tvOS 17.0+
- watchOS 10.0+
- visionOS 1.0+
- Linux
- Windows

### Toolchain

- Swift 6.2+

## Installation

### Swift Package Manager

Add PyanInject to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/percypyan/PyanInject.git", .upToNextMajor("0.1.0"))
]
```

## Quick Start

```swift
import PyanInject

// Create a container
let container = Container()
    .registerSingleton(ConfigService.self, ConfigService())
    .register(NetworkService.self) { container in
		NetworkService(config: <~container)
    }

// Resolve dependencies
let network = container.resolve(NetworkService.self)
let config: ConfigService = <~container
```

## Documentation

For detailed usage and examples, see the [Getting Started](Sources/PyanInject/PyanInject.docc/GettingStarted.md) guide.

## AI disclaimer

The code of this package is **entirely human-written**.
However, AI has been used to _generate unit tests suites and documentation_. Every generated bit of code or
documentation has been **reviewed and approved by a human developer**.

## License

The repository use an MIT licence.

See [LICENSE](LICENSE.md) file for details.
