//
//  SwiftUINavigationContextPushPopTests.swift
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
final class SwiftUINavigationContextPushPopTests: XCTestCase {

    private func makeContext() -> (NavigationState, SwiftUINavigationContext) {
        let state = NavigationState(root: Dest.root)
        let context = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        return (state, context)
    }

    // T011
    func testPushAppendsToPath() {
        let (state, ctx) = makeContext()

        ctx.push(Dest.a)

        XCTAssertEqual(state.path.count, 1)
        XCTAssertEqual(state.path.last, AnyNavigationDestination(Dest.a))
    }

    func testPushMultipleMaintainsOrder() {
        let (state, ctx) = makeContext()

        ctx.push(Dest.a)
        ctx.push(Dest.b)
        ctx.push(Dest.c)

        XCTAssertEqual(state.path, [
            AnyNavigationDestination(Dest.a),
            AnyNavigationDestination(Dest.b),
            AnyNavigationDestination(Dest.c)
        ])
    }

    func testPopRemovesLast() {
        let (state, ctx) = makeContext()
        ctx.push(Dest.a)
        ctx.push(Dest.b)

        ctx.pop()

        XCTAssertEqual(state.path, [AnyNavigationDestination(Dest.a)])
    }

    func testPopToRootEmptiesPath() {
        let (state, ctx) = makeContext()
        ctx.push(Dest.a)
        ctx.push(Dest.b)
        ctx.push(Dest.c)

        ctx.popToRoot()

        XCTAssertTrue(state.path.isEmpty)
    }

    func testPopOnEmptyPathIsNoOp() {
        let (state, ctx) = makeContext()

        ctx.pop()

        XCTAssertTrue(state.path.isEmpty)
    }
}
