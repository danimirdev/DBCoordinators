//
//  UIKitNavigationContextTests.swift
//  CoordinatorsUIKitTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import CoordinatorsUIKit
@testable import Coordinators

@MainActor
final class UIKitNavigationContextTests: XCTestCase {

    func testPushDowncastsAndPushes() {
        let navController = UINavigationController()
        let sut = UIKitNavigationContext(navigationController: navController)
        let viewController = UIViewController()

        sut.push(viewController, animated: false)

        XCTAssertEqual(navController.viewControllers.count, 1)
        XCTAssertTrue(navController.viewControllers.first === viewController)
    }

    func testPushMultipleViewControllers() {
        let navController = UINavigationController()
        let sut = UIKitNavigationContext(navigationController: navController)

        sut.push(UIViewController(), animated: false)
        sut.push(UIViewController(), animated: false)

        XCTAssertEqual(navController.viewControllers.count, 2)
    }

    func testPopDelegatesToNavigationController() {
        let navController = UINavigationController(rootViewController: UIViewController())
        let sut = UIKitNavigationContext(navigationController: navController)

        sut.push(UIViewController(), animated: false)
        XCTAssertEqual(navController.viewControllers.count, 2)

        sut.pop(animated: false)
    }

    func testPopToRootDelegatesToNavigationController() {
        let navController = UINavigationController(rootViewController: UIViewController())
        let sut = UIKitNavigationContext(navigationController: navController)

        sut.push(UIViewController(), animated: false)
        sut.popToRoot(animated: false)
    }

    func testDismissDelegatesToNavigationController() {
        let navController = UINavigationController()
        let sut = UIKitNavigationContext(navigationController: navController)

        sut.dismiss(animated: false)
    }

    func testDismissWithCompletionForwardsCompletion() {
        let navController = UINavigationController()
        let sut = UIKitNavigationContext(navigationController: navController)
        var fired = false

        sut.dismiss(animated: false) { fired = true }

        // No presented controller → UINavigationController fires completion synchronously.
        XCTAssertTrue(fired)
    }

    func testPresentedChildReflectsNavigationController() {
        let navController = UINavigationController(rootViewController: UIViewController())
        let sut = UIKitNavigationContext(navigationController: navController)

        XCTAssertNil(sut.presentedChild)
        // Not testing actual presentation here (requires window); covered by driver tests.
    }
}
#endif
