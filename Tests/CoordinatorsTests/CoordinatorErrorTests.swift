//
//  CoordinatorErrorTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import XCTest
@testable import Coordinators

final class CoordinatorErrorTests: XCTestCase {

    func testEqualCasesAreEqual() {
        XCTAssertEqual(CoordinatorError.duplicateChild, .duplicateChild)
        XCTAssertEqual(CoordinatorError.alreadyParented, .alreadyParented)
        XCTAssertEqual(CoordinatorError.missingParent, .missingParent)
        XCTAssertEqual(CoordinatorError.invalidChildCount, .invalidChildCount)
        XCTAssertEqual(CoordinatorError.selectedChildOutOfRange, .selectedChildOutOfRange)
        XCTAssertEqual(CoordinatorError.selectedChildNotFound, .selectedChildNotFound)
    }

    func testDifferentCasesAreNotEqual() {
        XCTAssertNotEqual(CoordinatorError.duplicateChild, .alreadyParented)
        XCTAssertNotEqual(CoordinatorError.invalidChildCount, .selectedChildOutOfRange)
        XCTAssertNotEqual(CoordinatorError.missingParent, .selectedChildNotFound)
    }

    func testErrorConformance() {
        let error: Error = CoordinatorError.duplicateChild
        XCTAssertTrue(error is CoordinatorError)
    }
}
