import Testing
import Foundation
import Observation

@testable import PyanInject

// MARK: - Basic Registration and Resolution

@MainActor
@Suite("Basic Registration and Resolution")
struct BasicRegistrationAndResolution {

    @Test("Register and resolve factory dependency")
    func registerAndResolveFactory() {
        let container = Container()
            .register(SomeTestClass.self) { _ in SomeTestClass(name: "Factory") }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved.name == "Factory")
    }

    @Test("Register and resolve singleton dependency")
    func registerAndResolveSingleton() {
        let container = Container()
            .registerSingleton(SomeTestStruct.self) { _ in SomeTestStruct(name: "Singleton") }

        let resolved = container.resolve(SomeTestStruct.self)
        #expect(resolved.name == "Singleton")
    }

    @Test("Register and resolve protocol-based dependency")
    func registerAndResolveProtocol() {
        let container = Container()
			.registerSingleton((any SomeTestProtocol).self) { _ in SomeConformingTestClass(aName: "Protocol") }

		let resolved = container.resolve((any SomeTestProtocol).self)
        #expect(resolved.aName == "Protocol")
    }

    @Test("Handle generic types (Optional types)")
    func handleGenericTypes() {
        let container = Container()
            .registerSingleton(SomeTestClass?.self) { _ in SomeTestClass(name: "Optional") }

        let resolved = container.resolve(SomeTestClass?.self)
        #expect(resolved?.name == "Optional")
    }

	@Test("Types sharing a name in different scopes resolve independently")
	func sameNamedTypesResolveIndependently() {
		let container = Container()
			.register(FirstScope.Service.self) { _ in FirstScope.Service(name: "First") }
			.register(SecondScope.Service.self) { _ in SecondScope.Service(name: "Second") }

		#expect(container.resolve(FirstScope.Service.self).name == "First")
		#expect(container.resolve(SecondScope.Service.self).name == "Second")
	}
}

// MARK: - Factory Behavior

@MainActor
@Suite("Factory Behavior")
struct FactoryBehavior {

    @Test("Factory creates new instance on each resolve")
    func factoryCreatesNewInstances() {
        let container = Container()
            .register(SomeTestClass.self) { _ in SomeTestClass(name: "Factory") }

        let first = container.resolve(SomeTestClass.self)
        let second = container.resolve(SomeTestClass.self)

        #expect(first.name == "Factory")
        #expect(second.name == "Factory")
        #expect(first !== second)
    }

    @Test("Factory works with value types")
    func factoryWithValueTypes() {
        var counter = 0
        let container = Container()
            .register(SomeTestStruct.self) { _ in
                counter += 1
                return SomeTestStruct(name: "Value-\(counter)")
            }

        let first = container.resolve(SomeTestStruct.self)
        let second = container.resolve(SomeTestStruct.self)

        #expect(first.name == "Value-1")
        #expect(second.name == "Value-2")
        #expect(counter == 2)
    }

    @Test("Factory works with reference types")
    func factoryWithReferenceTypes() {
        var counter = 0
        let container = Container()
            .register(SomeTestClass.self) { _ in
                counter += 1
                return SomeTestClass(name: "Reference-\(counter)")
            }

        let first = container.resolve(SomeTestClass.self)
        let second = container.resolve(SomeTestClass.self)

        #expect(first.name == "Reference-1")
        #expect(second.name == "Reference-2")
        #expect(first !== second)
        #expect(counter == 2)
    }
}

// MARK: - Singleton Behavior

@MainActor
@Suite("Singleton Behavior")
struct SingletonBehavior {

    @Test("Singleton returns same instance on multiple resolves (reference type)")
    func singletonReturnsSameReferenceInstance() {
        var callCount = 0
        let container = Container()
            .registerSingleton(SomeTestClass.self) { _ in
                callCount += 1
                return SomeTestClass(name: "Singleton")
            }

        let first = container.resolve(SomeTestClass.self)
        let second = container.resolve(SomeTestClass.self)

        #expect(first === second)
        #expect(first.name == "Singleton")
        #expect(callCount == 1)
    }

    @Test("Singleton returns equal values on multiple resolves (value type)")
    func singletonReturnsEqualValueInstances() {
        var callCount = 0
        let container = Container()
            .registerSingleton(SomeTestStruct.self) { _ in
                callCount += 1
                return SomeTestStruct(name: "ValueSingleton")
            }

        let first = container.resolve(SomeTestStruct.self)
        let second = container.resolve(SomeTestStruct.self)

        #expect(first == second)
        #expect(first.name == "ValueSingleton")
        #expect(callCount == 1)
    }

    @Test("Singleton factory not called until first resolve (lazy initialization)")
    func singletonLazilyInitialized() {
        var factoryCallCount = 0
        let container = Container()
            .registerSingleton(SomeTestClass.self) { _ in
                factoryCallCount += 1
                return SomeTestClass(name: "Lazy")
            }

        #expect(factoryCallCount == 0)

        let first = container.resolve(SomeTestClass.self)
        #expect(factoryCallCount == 1)

        let second = container.resolve(SomeTestClass.self)
        #expect(factoryCallCount == 1)
        #expect(first === second)
    }
}

// MARK: - Resolution Priority

@MainActor
@Suite("Resolution Priority")
struct ResolutionPriority {

    @Test("Singleton preferred over factory when both registered")
    func singletonPreferredOverFactory() {
        let singletonInstance = SomeTestClass(name: "Singleton")
        var factoryCallCount = 0

        let container = Container()
            .register(SomeTestClass.self) { _ in
                factoryCallCount += 1
                return SomeTestClass(name: "Factory")
            }
            .registerSingleton(SomeTestClass.self) { _ in singletonInstance }

        let resolved = container.resolve(SomeTestClass.self)

        #expect(resolved === singletonInstance)
        #expect(resolved.name == "Singleton")
        #expect(factoryCallCount == 0)
    }

    @Test("Factory used when allowSingleton is false")
    func factoryUsedWhenSingletonDisallowed() {
        let singletonInstance = SomeTestClass(name: "Singleton")
        var factoryCallCount = 0

        let container = Container()
            .registerSingleton(SomeTestClass.self) { _ in singletonInstance }
            .register(SomeTestClass.self) { _ in
                factoryCallCount += 1
                return SomeTestClass(name: "Factory")
            }

        let resolved = container.resolve(SomeTestClass.self, allowSingleton: false)

        #expect(resolved.name == "Factory")
        #expect(resolved !== singletonInstance)
        #expect(factoryCallCount == 1)
    }

    @Test("Factory used when no singleton registered")
    func factoryUsedWhenNoSingleton() {
        var factoryCallCount = 0
        let container = Container()
            .register(SomeTestClass.self) { _ in
                factoryCallCount += 1
                return SomeTestClass(name: "Factory")
            }

        let first = container.resolve(SomeTestClass.self)
        let second = container.resolve(SomeTestClass.self)

        #expect(first.name == "Factory")
        #expect(second.name == "Factory")
        #expect(first !== second)
        #expect(factoryCallCount == 2)
    }
}

// MARK: - Dependency Injection

@MainActor
@Suite("Dependency Injection")
struct DependencyInjection {

    @Test("Container injects itself into factory")
    func containerSelfInjection() {
        let container = Container()
            .registerSingleton(SomeTestStruct.self) { _ in SomeTestStruct(name: "Dependency") }
            .register(SomeTestClass.self) { container in
                let dependency = container.resolve(SomeTestStruct.self)
                return SomeTestClass(name: dependency.name)
            }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved.name == "Dependency")
    }

    @Test("Singleton resolves other dependencies during initialization")
    func singletonResolvesDependencies() {
        let container = Container()
            .registerSingleton(SomeTestStruct.self) { _ in SomeTestStruct(name: "Base") }
            .registerSingleton(SomeTestClass.self) { container in
                let dependency = container.resolve(SomeTestStruct.self)
                return SomeTestClass(name: "Uses-\(dependency.name)")
            }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved.name == "Uses-Base")
    }

    @Test("Complex dependency chain resolution")
    func complexDependencyChain() {
        let container = Container()
            .registerSingleton(SomeTestStruct.self) { _ in SomeTestStruct(name: "Base") }
            .registerSingleton(SomeConformingTestClass.self) { container in
                let base = container.resolve(SomeTestStruct.self)
                return SomeConformingTestClass(aName: "Middle-\(base.name)")
            }
            .register(SomeTestClass.self) { container in
                let middle = container.resolve(SomeConformingTestClass.self)
                return SomeTestClass(name: "Top-\(middle.aName)")
            }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved.name == "Top-Middle-Base")
    }
}

// MARK: - Override Configuration

@MainActor
@Suite("Override Configuration")
struct OverrideConfiguration {

    @Test("Factory override allowed when overrides enabled")
    func factoryOverrideAllowed() {
        let container = Container(overridableDependencies: true)
            .register(SomeTestClass.self) { _ in SomeTestClass(name: "First") }
            .register(SomeTestClass.self) { _ in SomeTestClass(name: "Second") }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved.name == "Second")
    }

    @Test("Singleton override allowed when overrides enabled")
    func singletonOverrideAllowed() {
        let container = Container(overridableDependencies: true)
            .registerSingleton(SomeTestClass.self) { _ in SomeTestClass(name: "First") }
            .registerSingleton(SomeTestClass.self) { _ in SomeTestClass(name: "Second") }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved.name == "Second")
    }

    @Test("Override replaces already-resolved singleton")
    func overrideReplacesResolvedSingleton() {
        let firstInstance = SomeTestClass(name: "First")
        let secondInstance = SomeTestClass(name: "Second")

        let container = Container(overridableDependencies: true)
            .registerSingleton(SomeTestClass.self) { _ in firstInstance }

        let first = container.resolve(SomeTestClass.self)
        #expect(first === firstInstance)

        _ = container.registerSingleton(SomeTestClass.self) { _ in secondInstance }

        let resolved = container.resolve(SomeTestClass.self)
        #expect(resolved === secondInstance)
        #expect(resolved !== firstInstance)
    }

	@Test("Override check does not fail for factory and singleton of the same type")
	func overrideCheckNotFailingForSingletonAndFactoryOfSameType() {
		let container = Container()
			.registerSingleton(SomeTestClass.self) { _ in SomeTestClass(name: "Singleton") }
			.register(SomeTestClass.self) { _ in SomeTestClass(name: "Facotry") }

		let first = container.resolve(SomeTestClass.self)
		#expect(first.name == "Singleton")
	}
}

// MARK: - Convenience API

@MainActor
@Suite("Convenience API")
struct ConvenienceAPI {

    @Test("Registration methods are chainable")
    func registrationMethodsChainable() {
        let result = Container()
            .register(SomeTestClass.self) { _ in SomeTestClass(name: "Factory") }
            .registerSingleton(SomeTestStruct.self) { _ in SomeTestStruct(name: "Singleton") }
            .registerSingleton(SomeConformingTestClass.self) { _ in SomeConformingTestClass(aName: "Another") }

        #expect(result.resolve(SomeTestClass.self).name == "Factory")
        #expect(result.resolve(SomeTestStruct.self).name == "Singleton")
        #expect(result.resolve(SomeConformingTestClass.self).aName == "Another")
    }

    @Test("Autoclosure factory registration works")
    func autoclosureFactoryRegistration() {
        let container = Container()
			.register(type: SomeTestStruct.self, SomeTestStruct(name: "AutoFactory"))

        let first = container.resolve(SomeTestStruct.self)
        let second = container.resolve(SomeTestStruct.self)

        #expect(first.name == "AutoFactory")
        #expect(second.name == "AutoFactory")
        #expect(first == second)
    }

	@Test("Autoclosure factory registration with type inference works")
	func autoclosureFactoryRegistrationWithTypeInference() {
		let container = Container()
			.register(SomeTestStruct(name: "AutoFactory"))

		let first = container.resolve(SomeTestStruct.self)
		let second = container.resolve(SomeTestStruct.self)

		#expect(first.name == "AutoFactory")
		#expect(second.name == "AutoFactory")
		#expect(first == second)
	}

    @Test("Autoclosure singleton registration works")
    func autoclosureSingletonRegistration() {
        let container = Container()
			.registerSingleton(type: SomeTestClass.self, SomeTestClass(name: "AutoSingleton"))

        let first = container.resolve(SomeTestClass.self)
        let second = container.resolve(SomeTestClass.self)

        #expect(first === second)
    }

	@Test("Autoclosure singleton registration with type inference works")
	func autoclosureSingletonRegistrationWithTypeInference() {
		let container = Container()
			.registerSingleton(SomeTestClass(name: "AutoSingleton"))

		let first = container.resolve(SomeTestClass.self)
		let second = container.resolve(SomeTestClass.self)

		#expect(first === second)
	}

    @Test("Prefix resolve operator (<~) works")
    func prefixResolveOperator() {
        let instance = SomeTestClass(name: "Operator")
        let container = Container()
            .registerSingleton(SomeTestClass.self) { _ in instance }
            .register(SomeTestStruct.self) { _ in SomeTestStruct(name: UUID().uuidString) }

        let resolved: SomeTestClass = <~container
        let resolvedStruct: SomeTestStruct = <~container
        let resolvedStruct2: SomeTestStruct = <~container

        #expect(resolved === instance)
        #expect(resolvedStruct.name != "Operator")
        #expect(resolvedStruct2.name != "Operator")
        #expect(resolvedStruct.name != resolvedStruct2.name)
    }

    @Test("Prefix factory-only operator (<+~) works")
    func prefixFactoryOnlyOperator() {
        let container = Container()
            .registerSingleton(SomeTestClass.self) { _ in SomeTestClass(name: "Singleton") }
            .register(SomeTestClass.self) { _ in SomeTestClass(name: "Factory") }

        let resolved: SomeTestClass = <+~container
        #expect(resolved.name == "Factory")
    }
}

// MARK: - Resolver API

@MainActor
@Suite("Resolver API")
struct ResolverAPI {

	@Test("Prefix resolve operator (<~) works")
	func prefixResolveOperator() {
		let instance = SomeTestClass(name: "Operator")
		let container = Container()
			.registerSingleton(SomeTestClass.self) { _ in instance }
			.register(SomeTestStruct.self) { _ in SomeTestStruct(name: UUID().uuidString) }

		let resolver = Resolver(container)
		let resolved: SomeTestClass = <~resolver
		let resolvedStruct: SomeTestStruct = <~resolver
		let resolvedStruct2: SomeTestStruct = <~resolver

		#expect(resolved === instance)
		#expect(resolvedStruct.name != "Operator")
		#expect(resolvedStruct2.name != "Operator")
		#expect(resolvedStruct.name != resolvedStruct2.name)
	}

	@Test("Prefix factory-only operator (<+~) works")
	func prefixFactoryOnlyOperator() {
		let container = Container()
			.registerSingleton(SomeTestClass.self) { _ in SomeTestClass(name: "Singleton") }
			.register(SomeTestClass.self) { _ in SomeTestClass(name: "Factory") }

		let resolver = Resolver(container)
		let resolved: SomeTestClass = <+~resolver
		#expect(resolved.name == "Factory")
	}
}

// MARK: - Observation

@MainActor
@Suite("Observation")
struct ObservationBehavior {

	@Test("First resolution of a singleton does not notify observers")
	func firstSingletonResolutionDoesNotNotifyObservers() async {
		let container = Container()
			.registerSingleton(type: SomeTestStruct.self, SomeTestStruct(name: "Observed"))
			.registerSingleton(type: SomeTestClass.self, SomeTestClass(name: "Unrelated"))
		_ = container.resolve(SomeTestStruct.self)

		await confirmation(expectedCount: 0) { notified in
			withObservationTracking {
				_ = container.resolve(SomeTestStruct.self)
			} onChange: {
				notified()
			}
			_ = container.resolve(SomeTestClass.self)
		}
	}
}

// MARK: - Isolation

@Suite("Isolation")
struct Isolation {

	@Test("Factory registered off the main actor resolves its dependencies")
	func factoryRegisteredOffMainActorResolvesDependencies() async {
		let container = await Container()
		await container.register(SomeTestStruct.self) { _ in SomeTestStruct(name: "Dependency") }
		await container.register([SomeTestStruct].self) { resolver in [resolver.resolve()] }

		let resolved = await container.resolve([SomeTestStruct].self)

		#expect(resolved == [SomeTestStruct(name: "Dependency")])
	}
}
