//
//  TabContainerCoordinatorTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import XCTest
@testable import Coordinators

private final class FakeTab: BaseCoordinator<Void>, TabContainerCoordinator {
    var _selectedIndex = 0
    var simulateTabCount: Int?
    var selectedIndex: Int { _selectedIndex }
    func selectedChild() throws -> AnyCoordinator {
        if let driverCount = simulateTabCount, driverCount != children.count {
            throw CoordinatorError.invalidChildCount
        }
        guard _selectedIndex >= 0, _selectedIndex < children.count else {
            throw CoordinatorError.selectedChildOutOfRange
        }
        return children[_selectedIndex]
    }
}

private final class Leaf: BaseCoordinator<Void> {}

@MainActor
final class TabContainerCoordinatorTests: XCTestCase {

    func testSelectedChildReturnsChildAtSelectedIndex() throws {
        let tab = FakeTab()
        let a = Leaf()
        let b = Leaf()
        let c = Leaf()
        try tab.addChild(a)
        try tab.addChild(b)
        try tab.addChild(c)
        tab._selectedIndex = 2

        let selected = try tab.selectedChild()
        XCTAssertTrue(selected === c)
    }

    func testSelectedChildOutOfRangeWhenEmpty() {
        let tab = FakeTab()

        XCTAssertThrowsError(try tab.selectedChild()) { error in
            XCTAssertEqual(error as? CoordinatorError, .selectedChildOutOfRange)
        }
    }

    func testSelectedChildOutOfRangeWhenIndexTooLarge() throws {
        let tab = FakeTab()
        try tab.addChild(Leaf())
        tab._selectedIndex = 5

        XCTAssertThrowsError(try tab.selectedChild()) { error in
            XCTAssertEqual(error as? CoordinatorError, .selectedChildOutOfRange)
        }
    }

    func testInvalidChildCountWhenDriverMismatch() throws {
        let tab = FakeTab()
        try tab.addChild(Leaf())
        tab.simulateTabCount = 3 // driver reports 3 tabs but only 1 child

        XCTAssertThrowsError(try tab.selectedChild()) { error in
            XCTAssertEqual(error as? CoordinatorError, .invalidChildCount)
        }
    }

    func testFindTopFollowsSelectedTab() throws {
        let tab = FakeTab()
        let a = Leaf()
        let b = Leaf()
        try tab.addChild(a)
        try tab.addChild(b)
        tab._selectedIndex = 1

        XCTAssertTrue(tab.findTop() === b)

        tab._selectedIndex = 0
        XCTAssertTrue(tab.findTop() === a)
    }
}
