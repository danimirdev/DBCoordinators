//
//  DeepLinkTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
@testable import CoordinatorsSwiftUI

private enum Dest: NavigationDestination {
    case root
    case a
    case b
    case c
}

@MainActor
final class DeepLinkTests: XCTestCase {

    // T012 — atomic replacement for FR-011 / SC-006.
    func testReplacePathAssignsInASingleMutation() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())

        ctx.replacePath([Dest.a, Dest.b, Dest.c])

        XCTAssertEqual(state.path, [
            AnyNavigationDestination(Dest.a),
            AnyNavigationDestination(Dest.b),
            AnyNavigationDestination(Dest.c)
        ])
    }

    func testReplacePathCanReset() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        ctx.push(Dest.a)
        ctx.push(Dest.b)

        ctx.replacePath([])

        XCTAssertTrue(state.path.isEmpty)
    }

    func testReplacePathSupportsThreeLevelDeepLink() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())

        ctx.replacePath([Dest.a, Dest.b, Dest.c])

        XCTAssertEqual(state.path.count, 3)
    }
}
