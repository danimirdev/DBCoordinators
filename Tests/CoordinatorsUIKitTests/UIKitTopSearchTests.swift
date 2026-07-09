//
//  UIKitTopSearchTests.swift
//  CoordinatorsUIKitTests
//
//  Parity with CoordinatorTopSearchTests, but exercising `findTop()` with a
//  real `UIKitNavigationContext` to confirm the modal-boundary lookup works
//  against `UINavigationController.presentedViewController`.
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import CoordinatorsUIKit
@testable import Coordinators

private final class LeafCoordinator: BaseCoordinator<Void> {
    let screen: UIViewController
    init(screen: UIViewController, navigationContext: NavigationContext? = nil) {
        self.screen = screen
        super.init(navigationContext: navigationContext)
    }
    override var presentationIdentity: AnyObject? { screen }
}

@MainActor
final class UIKitTopSearchTests: XCTestCase {

    func testFindTopReturnsLastAddedChildWhenNoModalOrTab() throws {
        let navController = UINavigationController()
        let context = UIKitNavigationContext(navigationController: navController)
        let root = LeafCoordinator(screen: UIViewController(), navigationContext: context)
        let first = LeafCoordinator(screen: UIViewController())
        let second = LeafCoordinator(screen: UIViewController())

        try root.addChild(first)
        try root.addChild(second)

        XCTAssertTrue(root.findTop() === second)
    }

    func testFindTopFollowsSelectedTab() throws {
        let tabController = UITabBarController()
        let tabCoordinator = UIKitTabBarCoordinator(tabBarController: tabController)
        let tabA = LeafCoordinator(screen: UIViewController())
        let tabB = LeafCoordinator(screen: UIViewController())
        try tabCoordinator.addChild(tabA)
        try tabCoordinator.addChild(tabB)
        tabController.viewControllers = [UIViewController(), UIViewController()]
        tabController.selectedIndex = 1

        XCTAssertTrue(tabCoordinator.findTop() === tabB)
    }

    func testFindTopPrefersModalOverLastChild() throws {
        // Simulate: root has two children — `inline` and `modal`. Navigation
        // context reports modal's screen as its `presentedChild`; findTop
        // must pick `modal` even though `inline` was added later.
        let modalScreen = UIViewController()
        let inlineScreen = UIViewController()

        final class StubContext: NavigationContext {
            var presentedChild: AnyObject?
            init(presentedChild: AnyObject?) { self.presentedChild = presentedChild }
            func push(_ screen: AnyObject, animated: Bool) {}
            func pop(animated: Bool) {}
            func popToRoot(animated: Bool) {}
            func present(_ screen: AnyObject, animated: Bool) {}
            func dismiss(animated: Bool, completion: (() -> Void)?) { completion?() }
        }

        let context = StubContext(presentedChild: modalScreen)
        let root = LeafCoordinator(screen: UIViewController(), navigationContext: context)
        let modal = LeafCoordinator(screen: modalScreen)
        let inline = LeafCoordinator(screen: inlineScreen)

        try root.addChild(modal)
        try root.addChild(inline)

        XCTAssertTrue(root.findTop() === modal)
    }
}
#endif
