//
//  UIKitTabBarCoordinatorTests.swift
//  CoordinatorsUIKitTests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import CoordinatorsUIKit
@testable import Coordinators

private final class Leaf: BaseCoordinator<Void> {}

@MainActor
final class UIKitTabBarCoordinatorTests: XCTestCase {

    func testSelectedIndexReflectsTabBarController() throws {
        let controller = UITabBarController()
        let sut = UIKitTabBarCoordinator(tabBarController: controller)
        let a = Leaf()
        let b = Leaf()
        try sut.addChild(a)
        try sut.addChild(b)
        controller.viewControllers = [UIViewController(), UIViewController()]
        controller.selectedIndex = 1

        XCTAssertEqual(sut.selectedIndex, 1)
    }

    func testSelectedChildReturnsCorrectChild() throws {
        let controller = UITabBarController()
        let sut = UIKitTabBarCoordinator(tabBarController: controller)
        let a = Leaf()
        let b = Leaf()
        try sut.addChild(a)
        try sut.addChild(b)
        controller.viewControllers = [UIViewController(), UIViewController()]
        controller.selectedIndex = 0

        XCTAssertTrue(try sut.selectedChild() === a)

        controller.selectedIndex = 1
        XCTAssertTrue(try sut.selectedChild() === b)
    }

    func testInvalidChildCountWhenTabsMismatch() throws {
        let controller = UITabBarController()
        let sut = UIKitTabBarCoordinator(tabBarController: controller)
        try sut.addChild(Leaf())
        controller.viewControllers = [UIViewController(), UIViewController()]

        XCTAssertThrowsError(try sut.selectedChild()) { error in
            XCTAssertEqual(error as? CoordinatorError, .invalidChildCount)
        }
    }

    func testSelectedChildOutOfRangeWhenEmpty() {
        let controller = UITabBarController()
        let sut = UIKitTabBarCoordinator(tabBarController: controller)

        XCTAssertThrowsError(try sut.selectedChild()) { error in
            // tabCount 0 == children 0 → passes count check, then selectedIndex 0 ≥ 0 but ≥ children.count
            XCTAssertEqual(error as? CoordinatorError, .selectedChildOutOfRange)
        }
    }

    func testPresentationIdentityReturnsTabBarController() {
        let controller = UITabBarController()
        let sut = UIKitTabBarCoordinator(tabBarController: controller)

        XCTAssertTrue(sut.presentationIdentity === controller)
    }
}
#endif
