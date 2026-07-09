//
//  SampleTabFlowTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//
//  Consumer-style integration: builds a tab flow using ONLY the public
//  symbols from `Coordinators` and `CoordinatorsSwiftUI` (no `@testable`).

import XCTest
import Coordinators
import CoordinatorsSwiftUI

private final class SampleLeaf: BaseCoordinator<Void> {}

@MainActor
final class SampleTabFlowTests: XCTestCase {

    func testTabSelectionDrivesFindTop() throws {
        let tabCoordinator = SwiftUITabContainerCoordinator()
        let articles = SampleLeaf()
        let settings = SampleLeaf()
        try tabCoordinator.addChild(articles)
        try tabCoordinator.addChild(settings)

        tabCoordinator.selectedIndex = 1
        XCTAssertTrue(tabCoordinator.findTop() === settings)

        tabCoordinator.selectedIndex = 0
        XCTAssertTrue(tabCoordinator.findTop() === articles)
    }

    func testNestedChildrenWithinSelectedTab() throws {
        let tabCoordinator = SwiftUITabContainerCoordinator()
        let articles = SampleLeaf()
        let settings = SampleLeaf()
        let detail = SampleLeaf()
        try tabCoordinator.addChild(articles)
        try tabCoordinator.addChild(settings)
        try articles.addChild(detail)

        tabCoordinator.selectedIndex = 0
        XCTAssertTrue(tabCoordinator.findTop() === detail)

        tabCoordinator.selectedIndex = 1
        XCTAssertTrue(tabCoordinator.findTop() === settings)
    }

    func testTabChildFinishPreservesOtherTabs() throws {
        let tabCoordinator = SwiftUITabContainerCoordinator()
        let articles = SampleLeaf()
        let settings = SampleLeaf()
        let detail = SampleLeaf()
        try tabCoordinator.addChild(articles)
        try tabCoordinator.addChild(settings)
        try articles.addChild(detail)

        detail.finish((), dismiss: false)

        XCTAssertTrue(articles.children.isEmpty)
        XCTAssertEqual(tabCoordinator.children.count, 2)
    }
}
