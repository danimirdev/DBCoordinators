//
//  CoordinatorNavigationHelpersTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import XCTest
@testable import Coordinators

private final class HelperCoord: BaseCoordinator<Void> {}

@MainActor
final class CoordinatorNavigationHelpersTests: XCTestCase {

    func testPushForwardsWithAnimatedTrueByDefault() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)
        let screen = NSObject()

        sut.push(screen)

        XCTAssertEqual(nav.pushCallCount, 1)
        XCTAssertTrue(nav.pushScreens.first === screen)
        XCTAssertEqual(nav.pushAnimatedFlags.first, true)
    }

    func testPushRespectsExplicitAnimatedFalse() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)

        sut.push(NSObject(), animated: false)

        XCTAssertEqual(nav.pushAnimatedFlags.first, false)
    }

    func testPopDefaultsAnimatedTrue() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)

        sut.pop()

        XCTAssertEqual(nav.popCallCount, 1)
        XCTAssertEqual(nav.popAnimatedFlags.first, true)
    }

    func testPopToRootDefaultsAnimatedTrue() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)

        sut.popToRoot()

        XCTAssertEqual(nav.popToRootCallCount, 1)
        XCTAssertEqual(nav.popToRootAnimatedFlags.first, true)
    }

    func testPresentDefaultsAnimatedTrue() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)
        let screen = NSObject()

        sut.present(screen)

        XCTAssertEqual(nav.presentCallCount, 1)
        XCTAssertTrue(nav.presentScreens.first === screen)
        XCTAssertEqual(nav.presentAnimatedFlags.first, true)
    }

    func testDismissDefaultsAnimatedTrueCompletionNil() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)

        sut.dismiss()

        XCTAssertEqual(nav.dismissCallCount, 1)
        XCTAssertEqual(nav.dismissAnimatedFlags.first, true)
    }

    func testDismissPassesCompletionThrough() {
        let nav = MockNavigationContext()
        let sut = HelperCoord(navigationContext: nav)
        var fired = false

        sut.dismiss { fired = true }

        XCTAssertTrue(fired)
    }
}
