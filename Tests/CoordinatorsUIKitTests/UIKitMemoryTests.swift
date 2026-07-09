//
//  UIKitMemoryTests.swift
//  CoordinatorsUIKitTests
//
//  Verifies that UIKit-backed coordinators do not form retain cycles when
//  wired to a real `UINavigationController`.
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import CoordinatorsUIKit
@testable import Coordinators

private final class LeafCoordinator: BaseCoordinator<Void> {}

@MainActor
final class UIKitMemoryTests: XCTestCase {

    func testChildDeallocatesAfterFinishWithUIKitContext() {
        weak var weakChild: LeafCoordinator?
        weak var weakContext: UIKitNavigationContext?

        autoreleasepool {
            let navController = UINavigationController(rootViewController: UIViewController())
            let context = UIKitNavigationContext(navigationController: navController)
            let child = LeafCoordinator(navigationContext: context)
            weakChild = child
            weakContext = context

            child.finish((), dismiss: false)
            // `child` and `context` go out of scope at end of autoreleasepool.
        }

        XCTAssertNil(weakChild, "Child coordinator must deallocate after finish")
        XCTAssertNil(weakContext, "Navigation context must deallocate when no coordinator holds it")
    }

    func testTabCoordinatorAndChildrenDeallocate() throws {
        weak var weakTab: UIKitTabBarCoordinator?
        weak var weakLeaf: LeafCoordinator?

        try autoreleasepool {
            let tabController = UITabBarController()
            let tab = UIKitTabBarCoordinator(tabBarController: tabController)
            let leaf = LeafCoordinator()
            weakTab = tab
            weakLeaf = leaf

            try tab.addChild(leaf)
            tab.finish((), dismiss: false)
        }

        XCTAssertNil(weakTab, "Tab coordinator must deallocate after finish")
        XCTAssertNil(weakLeaf, "Leaf child must deallocate after parent finish")
    }
}
#endif
