//
//  SwiftUITabContainerCoordinatorTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import XCTest
@testable import CoordinatorsSwiftUI
@testable import Coordinators

private final class Leaf: BaseCoordinator<Void> {}

@MainActor
final class SwiftUITabContainerCoordinatorTests: XCTestCase {

    func testDefaultSelectedIndexIsZero() {
        let sut = SwiftUITabContainerCoordinator()
        XCTAssertEqual(sut.selectedIndex, 0)
    }

    func testSelectedChildReturnsChildAtSelectedIndex() throws {
        let sut = SwiftUITabContainerCoordinator()
        let a = Leaf()
        let b = Leaf()
        try sut.addChild(a)
        try sut.addChild(b)

        XCTAssertTrue(try sut.selectedChild() === a)

        sut.selectedIndex = 1
        XCTAssertTrue(try sut.selectedChild() === b)
    }

    func testSelectedChildOutOfRangeWhenEmpty() {
        let sut = SwiftUITabContainerCoordinator()

        XCTAssertThrowsError(try sut.selectedChild()) { error in
            XCTAssertEqual(error as? CoordinatorError, .selectedChildOutOfRange)
        }
    }

    func testFindTopFollowsSelectedIndex() throws {
        let sut = SwiftUITabContainerCoordinator()
        let a = Leaf()
        let b = Leaf()
        try sut.addChild(a)
        try sut.addChild(b)

        sut.selectedIndex = 1
        XCTAssertTrue(sut.findTop() === b)

        sut.selectedIndex = 0
        XCTAssertTrue(sut.findTop() === a)
    }

    func testPresentationIdentityIsSelf() {
        let sut = SwiftUITabContainerCoordinator()
        XCTAssertTrue(sut.presentationIdentity === sut)
    }
}
