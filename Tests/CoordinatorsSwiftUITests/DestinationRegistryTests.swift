//
//  DestinationRegistryTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
import SwiftUI
@testable import CoordinatorsSwiftUI

private enum Dest: NavigationDestination {
    case greeting(name: String)
    case farewell
}

private enum OtherDest: NavigationDestination {
    case something
}

@MainActor
final class DestinationRegistryTests: XCTestCase {

    // T013
    func testRegisteredDestinationResolves() {
        let registry = DestinationRegistry()
        registry.register(Dest.self) { destination in
            if case .greeting(let name) = destination {
                Text("Hello, \(name)!")
            } else {
                Text("Goodbye")
            }
        }

        let resolved = registry.resolve(Dest.greeting(name: "World"))

        XCTAssertNotNil(resolved)
    }

    func testUnregisteredDestinationReturnsNil() {
        let registry = DestinationRegistry()

        let resolved = registry.resolve(OtherDest.something)

        XCTAssertNil(resolved)
    }

    func testRegistrationIsTypeScoped() {
        let registry = DestinationRegistry()
        registry.register(Dest.self) { _ in Text("Dest") }
        registry.register(OtherDest.self) { _ in Text("Other") }

        XCTAssertNotNil(registry.resolve(Dest.farewell))
        XCTAssertNotNil(registry.resolve(OtherDest.something))
    }
}
