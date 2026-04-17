//
//  NavigationBarConfigurationTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Foundation
@testable import Coordinators

final class NavigationBarConfigurationTests: XCTestCase {

    // T038: NavigationBarConfiguration stores leading items, trailing items, and title view
    func testStoresLeadingItems() {
        let item1 = NSObject()
        let item2 = NSObject()
        let config = NavigationBarConfiguration(leadingItems: [item1, item2])

        XCTAssertEqual(config.leadingItems.count, 2)
        XCTAssertTrue(config.leadingItems[0] === item1)
        XCTAssertTrue(config.leadingItems[1] === item2)
    }

    func testStoresTrailingItems() {
        let item = NSObject()
        let config = NavigationBarConfiguration(trailingItems: [item])

        XCTAssertEqual(config.trailingItems.count, 1)
        XCTAssertTrue(config.trailingItems.first === item)
    }

    func testStoresTitleView() {
        let titleView = NSObject()
        let config = NavigationBarConfiguration(titleView: titleView)

        XCTAssertTrue(config.titleView === titleView)
    }

    func testDefaultsToEmpty() {
        let config = NavigationBarConfiguration()

        XCTAssertTrue(config.leadingItems.isEmpty)
        XCTAssertTrue(config.trailingItems.isEmpty)
        XCTAssertNil(config.titleView)
    }

    func testStoresAllProperties() {
        let leading = NSObject()
        let trailing = NSObject()
        let title = NSObject()

        let config = NavigationBarConfiguration(
            leadingItems: [leading],
            trailingItems: [trailing],
            titleView: title
        )

        XCTAssertEqual(config.leadingItems.count, 1)
        XCTAssertEqual(config.trailingItems.count, 1)
        XCTAssertNotNil(config.titleView)
    }
}
