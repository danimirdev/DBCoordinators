//
//  UIKitNavigationContextReplacePathTests.swift
//  CoordinatorsUIKitTests
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import CoordinatorsUIKit
@testable import Coordinators

@MainActor
final class UIKitNavigationContextReplacePathTests: XCTestCase {

    func testReplacePathSetsViewControllersAtomically() {
        let navController = UINavigationController(rootViewController: UIViewController())
        let sut = UIKitNavigationContext(navigationController: navController)
        let a = UIViewController()
        let b = UIViewController()
        let c = UIViewController()

        sut.replacePath([a, b, c], animated: false)

        XCTAssertEqual(navController.viewControllers.count, 3)
        XCTAssertTrue(navController.viewControllers[0] === a)
        XCTAssertTrue(navController.viewControllers[1] === b)
        XCTAssertTrue(navController.viewControllers[2] === c)
    }

    func testReplacePathWithEmptyArrayClearsStack() {
        let navController = UINavigationController(rootViewController: UIViewController())
        let sut = UIKitNavigationContext(navigationController: navController)

        sut.replacePath([], animated: false)

        XCTAssertEqual(navController.viewControllers.count, 0)
    }

    func testReplacePathOverwritesExistingStack() {
        let navController = UINavigationController(rootViewController: UIViewController())
        let sut = UIKitNavigationContext(navigationController: navController)
        sut.push(UIViewController(), animated: false)
        sut.push(UIViewController(), animated: false)
        XCTAssertEqual(navController.viewControllers.count, 3)

        let replacement = UIViewController()
        sut.replacePath([replacement], animated: false)

        XCTAssertEqual(navController.viewControllers.count, 1)
        XCTAssertTrue(navController.viewControllers.first === replacement)
    }
}
#endif
