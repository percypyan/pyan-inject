//
//  TestModels.swift
//  PyanInject
//
//  Created by Perceval Archimbaud on 26/02/2026.
//

import Foundation

struct SomeTestStruct: Equatable {
	let name: String
}

class SomeTestClass: Equatable {
	let name: String

	init(name: String) {
		self.name = name
	}

	static func == (lhs: SomeTestClass, rhs: SomeTestClass) -> Bool {
		return lhs.name == rhs.name
	}
}

protocol SomeTestProtocol: Equatable {
	var aName: String { get }
}

extension SomeTestProtocol {
	static func == (lhs: Self, rhs: Self) -> Bool {
		return lhs.aName == rhs.aName
	}
}

class SomeConformingTestClass: SomeTestProtocol {
	let aName: String

	init(aName: String) {
		self.aName = aName
	}
}

struct SomeConformingTestStruct: SomeTestProtocol {
	let aName: String
}

enum FirstScope {
	struct Service {
		let name: String
	}
}

enum SecondScope {
	struct Service {
		let name: String
	}
}
