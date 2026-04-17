//
//  NavigationBarConfigurationUIKitTests.swift
//  CoordinatorsUIKitTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import CoordinatorsUIKit
@testable import Coordinators

final class NavigationBarConfigurationUIKitTests: XCTestCase {

    // T041: applyNavigationBarConfiguration sets correct items for LTR
    func testApplyConfigurationLTR() {
        let viewController = UIViewController()
        let leading = UIBarButtonItem(title: "Back", style: .plain, target: nil, action: nil)
        let trailing = UIBarButtonItem(title: "Done", style: .done, target: nil, action: nil)
        let titleView = UILabel()
        titleView.text = "Title"

        let config = NavigationBarConfiguration(
            leadingItems: [leading],
            trailingItems: [trailing],
            titleView: titleView
        )

        viewController.applyNavigationBarConfiguration(config, layoutDirection: .leftToRight)

        XCTAssertEqual(viewController.navigationItem.leftBarButtonItems?.count, 1)
        XCTAssertTrue(viewController.navigationItem.leftBarButtonItems?.first === leading)
        XCTAssertEqual(viewController.navigationItem.rightBarButtonItems?.count, 1)
        XCTAssertTrue(viewController.navigationItem.rightBarButtonItems?.first === trailing)
        XCTAssertTrue(viewController.navigationItem.titleView === titleView)
    }

    // T042: applyNavigationBarConfiguration swaps items for RTL
    func testApplyConfigurationRTL() {
        let viewController = UIViewController()
        let leading = UIBarButtonItem(title: "Back", style: .plain, target: nil, action: nil)
        let trailing = UIBarButtonItem(title: "Done", style: .done, target: nil, action: nil)

        let config = NavigationBarConfiguration(
            leadingItems: [leading],
            trailingItems: [trailing]
        )

        viewController.applyNavigationBarConfiguration(config, layoutDirection: .rightToLeft)

        // In RTL, leading goes to right side, trailing goes to left side
        XCTAssertEqual(viewController.navigationItem.leftBarButtonItems?.count, 1)
        XCTAssertTrue(viewController.navigationItem.leftBarButtonItems?.first === trailing)
        XCTAssertEqual(viewController.navigationItem.rightBarButtonItems?.count, 1)
        XCTAssertTrue(viewController.navigationItem.rightBarButtonItems?.first === leading)
    }

    func testApplyConfigurationWithNoTitleView() {
        let viewController = UIViewController()
        let config = NavigationBarConfiguration()

        viewController.applyNavigationBarConfiguration(config, layoutDirection: .leftToRight)

        XCTAssertNil(viewController.navigationItem.titleView)
        XCTAssertTrue(viewController.navigationItem.leftBarButtonItems?.isEmpty ?? true)
        XCTAssertTrue(viewController.navigationItem.rightBarButtonItems?.isEmpty ?? true)
    }
}
#endif
