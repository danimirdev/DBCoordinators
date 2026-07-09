//
//  SampleTabFlowTests.swift
//  CoordinatorsUIKitTests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//
//  Consumer-style integration: builds a tab flow using ONLY the public
//  symbols from `Coordinators` and `CoordinatorsUIKit` (no `@testable`).

#if canImport(UIKit)
import XCTest
import UIKit
import Coordinators
import CoordinatorsUIKit

private final class SampleLeaf: BaseCoordinator<Void> {}

@MainActor
final class SampleTabFlowTests: XCTestCase {

    func testTabSelectionDrivesFindTop() throws {
        let controller = UITabBarController()
        let tabCoordinator = UIKitTabBarCoordinator(tabBarController: controller)

        let articles = SampleLeaf()
        let settings = SampleLeaf()
        try tabCoordinator.addChild(articles)
        try tabCoordinator.addChild(settings)

        controller.viewControllers = [UIViewController(), UIViewController()]
        controller.selectedIndex = 1

        XCTAssertTrue(tabCoordinator.findTop() === settings)

        controller.selectedIndex = 0
        XCTAssertTrue(tabCoordinator.findTop() === articles)
    }

    func testTabChildFinishPreservesOtherTabs() throws {
        let controller = UITabBarController()
        let tabCoordinator = UIKitTabBarCoordinator(tabBarController: controller)
        let articles = SampleLeaf()
        let settings = SampleLeaf()
        try tabCoordinator.addChild(articles)
        try tabCoordinator.addChild(settings)
        controller.viewControllers = [UIViewController(), UIViewController()]

        let modal = SampleLeaf()
        try articles.addChild(modal)

        modal.finish((), dismiss: false)

        XCTAssertTrue(articles.children.isEmpty)
        XCTAssertEqual(tabCoordinator.children.count, 2,
                       "tab children must not be disturbed when a modal sub-tree finishes")
    }
}
#endif
