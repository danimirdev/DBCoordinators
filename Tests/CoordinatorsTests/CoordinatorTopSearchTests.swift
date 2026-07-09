//
//  CoordinatorTopSearchTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import XCTest
@testable import Coordinators

private final class Node: BaseCoordinator<Void> {
    let screen = NSObject()
    override var presentationIdentity: AnyObject? { screen }
}

private final class FakeTab: BaseCoordinator<Void>, TabContainerCoordinator {
    var _selectedIndex = 0
    var selectedIndex: Int { _selectedIndex }
    func selectedChild() throws -> AnyCoordinator {
        guard _selectedIndex >= 0, _selectedIndex < children.count else {
            throw CoordinatorError.selectedChildOutOfRange
        }
        return children[_selectedIndex]
    }
}

@MainActor
final class CoordinatorTopSearchTests: XCTestCase {

    func testSingleCoordinatorReturnsSelf() {
        let node = Node()
        XCTAssertTrue(node.findTop() === node)
    }

    func testLinearChainReturnsDeepestLeaf() throws {
        let a = Node()
        let b = Node()
        let c = Node()
        try a.addChild(b)
        try b.addChild(c)

        XCTAssertTrue(a.findTop() === c)
    }

    func testModalChildOverridesLastAddedPushedChild() throws {
        let parent = Node()
        parent.navigationContext = MockNavigationContext()
        let pushed = Node()
        let modal = Node()
        try parent.addChild(pushed)
        try parent.addChild(modal)
        let mock = parent.navigationContext as! MockNavigationContext
        mock.presentedChild = modal.screen

        XCTAssertTrue(parent.findTop() === modal)
    }

    func testWithoutModalFallsBackToLastAdded() throws {
        let parent = Node()
        parent.navigationContext = MockNavigationContext()
        let first = Node()
        let last = Node()
        try parent.addChild(first)
        try parent.addChild(last)

        XCTAssertTrue(parent.findTop() === last)
    }

    func testTabContainerFollowsSelection() throws {
        let tab = FakeTab()
        let t0 = Node()
        let t1 = Node()
        let t2 = Node()
        try tab.addChild(t0)
        try tab.addChild(t1)
        try tab.addChild(t2)
        tab._selectedIndex = 1

        XCTAssertTrue(tab.findTop() === t1)
    }

    func testTabContainerWithNestedChildren() throws {
        let tab = FakeTab()
        let t0 = Node()
        let t1 = Node()
        let deep = Node()
        try tab.addChild(t0)
        try tab.addChild(t1)
        try t1.addChild(deep)
        tab._selectedIndex = 1

        XCTAssertTrue(tab.findTop() === deep)
    }

    func testCycleShortCircuits() throws {
        // We can't easily create a real cycle through addChild's validation,
        // so we simulate by using the internal setParent hook directly.
        let a = Node()
        let b = Node()
        try a.addChild(b)
        // Manually create cycle: b.children contains a (bypassing addChild invariants)
        // Not easily possible with public API; instead, check that findTop is
        // safe against a self-referencing structure via same-node children append.
        // Use a stub subclass that manually injects itself as its own child.
        final class SelfLoop: BaseCoordinator<Void> {
            lazy var circular: [AnyCoordinator] = [self]
            override var children: [AnyCoordinator] { circular }
        }
        let loop = SelfLoop()
        let result = loop.findTop()
        XCTAssertTrue(result === loop, "cycle guard must terminate")
    }
}
