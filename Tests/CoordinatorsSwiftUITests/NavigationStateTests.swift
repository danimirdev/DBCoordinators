//
//  NavigationStateTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
import SwiftUI
@testable import CoordinatorsSwiftUI

private enum TestDestination: NavigationDestination {
    case root
    case detail(id: String)
    case settings
}

@MainActor
final class NavigationStateTests: XCTestCase {

    // T010
    func testInitialState() {
        let state = NavigationState(root: TestDestination.root)

        XCTAssertEqual(state.rootDestination, AnyNavigationDestination(TestDestination.root))
        XCTAssertTrue(state.path.isEmpty)
        XCTAssertNil(state.activeModal)
        XCTAssertTrue(state.children.isEmpty)
    }

    func testAppendPath() {
        let state = NavigationState(root: TestDestination.root)
        state.appendPath(AnyNavigationDestination(TestDestination.detail(id: "abc")))

        XCTAssertEqual(state.path.count, 1)
    }

    func testPopLastRemovesLast() {
        let state = NavigationState(root: TestDestination.root)
        state.appendPath(AnyNavigationDestination(TestDestination.detail(id: "abc")))
        state.appendPath(AnyNavigationDestination(TestDestination.settings))

        state.popLast()

        XCTAssertEqual(state.path.count, 1)
    }

    func testClearPathEmptiesStack() {
        let state = NavigationState(root: TestDestination.root)
        state.appendPath(AnyNavigationDestination(TestDestination.detail(id: "a")))
        state.appendPath(AnyNavigationDestination(TestDestination.detail(id: "b")))

        state.clearPath()

        XCTAssertTrue(state.path.isEmpty)
    }

    func testSetActiveModalRejectsSecondRequest() {
        let state = NavigationState(root: TestDestination.root)
        let first = ModalRequest(style: .sheet, content: { AnyView(EmptyView()) })
        let second = ModalRequest(style: .sheet, content: { AnyView(EmptyView()) })

        XCTAssertNoThrow(try state.setActiveModal(first).get())
        let secondResult = state.setActiveModal(second)

        switch secondResult {
        case .success:
            XCTFail("Second modal request should have been rejected")
        case .failure(let error):
            XCTAssertEqual(error, .alreadyPresented)
        }
    }

    func testClearActiveModalReturnsPrevious() {
        let state = NavigationState(root: TestDestination.root)
        let request = ModalRequest(style: .sheet, content: { AnyView(EmptyView()) })
        _ = state.setActiveModal(request)

        let previous = state.clearActiveModal()

        XCTAssertNotNil(previous)
        XCTAssertEqual(previous?.id, request.id)
        XCTAssertNil(state.activeModal)
    }
}
