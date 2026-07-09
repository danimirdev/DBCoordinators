//
//  MockNavigationContextTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Foundation
@testable import Coordinators

@MainActor
final class MockNavigationContextTests: XCTestCase {

    func testPushRecordsCallAndScreen() {
        let sut = MockNavigationContext()
        let screen = NSObject()

        sut.push(screen, animated: true)

        XCTAssertEqual(sut.pushCallCount, 1)
        XCTAssertTrue(sut.pushScreens.first === screen)
        XCTAssertEqual(sut.pushAnimatedFlags.first, true)
    }

    func testPopRecordsCall() {
        let sut = MockNavigationContext()

        sut.pop(animated: true)

        XCTAssertEqual(sut.popCallCount, 1)
    }

    func testPopToRootRecordsCall() {
        let sut = MockNavigationContext()

        sut.popToRoot(animated: false)

        XCTAssertEqual(sut.popToRootCallCount, 1)
    }

    func testPresentRecordsCallAndScreen() {
        let sut = MockNavigationContext()
        let screen = NSObject()

        sut.present(screen, animated: true)

        XCTAssertEqual(sut.presentCallCount, 1)
        XCTAssertTrue(sut.presentScreens.first === screen)
        XCTAssertTrue(sut.presentedChild === screen)
    }

    func testDismissRecordsCallAndCompletion() {
        let sut = MockNavigationContext()
        var fired = false

        sut.dismiss(animated: true) { fired = true }

        XCTAssertEqual(sut.dismissCallCount, 1)
        XCTAssertEqual(sut.dismissAnimatedFlags.first, true)
        XCTAssertTrue(fired)
        XCTAssertNil(sut.presentedChild)
    }

    func testDismissForwardingOverloadCallsCompletionVariant() {
        let sut = MockNavigationContext()

        sut.dismiss(animated: false)

        XCTAssertEqual(sut.dismissCallCount, 1)
        XCTAssertEqual(sut.dismissAnimatedFlags.first, false)
        XCTAssertNil(sut.dismissCompletions.first ?? nil)
    }

    func testMultipleOperationsTrackedIndependently() {
        let sut = MockNavigationContext()

        sut.push(NSObject(), animated: true)
        sut.push(NSObject(), animated: false)
        sut.pop(animated: true)
        sut.present(NSObject(), animated: true)
        sut.dismiss(animated: false)

        XCTAssertEqual(sut.pushCallCount, 2)
        XCTAssertEqual(sut.popCallCount, 1)
        XCTAssertEqual(sut.presentCallCount, 1)
        XCTAssertEqual(sut.dismissCallCount, 1)
        XCTAssertEqual(sut.pushScreens.count, 2)
    }
}
