//
//  SingletonDependency.swift
//  PyanInject
//
//  Created by Perceval Archimbaud on 26/02/2026.
//

enum SingletonDependency {
	case ready(Any)
	case lazy(Any)
}
