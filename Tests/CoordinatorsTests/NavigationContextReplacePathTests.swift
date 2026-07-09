//
//  NavigationContextReplacePathTests.swift
//  CoordinatorsTests
//

import XCTest
@testable import Coordinators

/// Minimal `NavigationContext` conformer that does NOT implement
/// `replacePath`, so the protocol extension's default is exercised.
@MainActor
private final class DefaultReplacePathStub: NavigationContext {
    private(set) var calls: [String] = []
    private(set) var pushedAnimatedFlags: [Bool] = []

    func push(_ screen: AnyObject, animated: Bool) {
        calls.append("push")
        pushedAnimatedFlags.append(animated)
    }
    func pop(animated: Bool) { calls.append("pop") }
    func popToRoot(animated: Bool) { calls.append("popToRoot") }
    func present(_ screen: AnyObject, animated: Bool) { calls.append("present") }
    func dismiss(animated: Bool, completion: (() -> Void)?) {
        calls.append("dismiss")
        completion?()
    }
}

@MainActor
final class NavigationContextReplacePathTests: XCTestCase {

    func testDefaultReplacePathPopsToRootThenPushesEach() {
        let sut = DefaultReplacePathStub()
        let a = NSObject()
        let b = NSObject()
        let c = NSObject()

        sut.replacePath([a, b, c], animated: true)

        XCTAssertEqual(sut.calls, ["popToRoot", "push", "push", "push"])
        // Only the final push animates so the user sees a single transition.
        XCTAssertEqual(sut.pushedAnimatedFlags, [false, false, true])
    }

    func testDefaultReplacePathWithEmptyArrayJustPopsToRoot() {
        let sut = DefaultReplacePathStub()

        sut.replacePath([], animated: true)

        XCTAssertEqual(sut.calls, ["popToRoot"])
    }

    func testDefaultReplacePathNotAnimatedPassesFalseToAllPushes() {
        let sut = DefaultReplacePathStub()
        let a = NSObject()
        let b = NSObject()

        sut.replacePath([a, b], animated: false)

        XCTAssertEqual(sut.pushedAnimatedFlags, [false, false])
    }
}
