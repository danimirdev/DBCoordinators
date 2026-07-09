//
//  BaseCoordinatorChildTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Combine
@testable import Coordinators

// MARK: - Test Helpers

private enum ParentResult {
    case done
}

private enum ChildResult: Equatable {
    case completed
    case cancelled
}

private enum GrandchildResult {
    case done
}

private final class ParentCoordinator: BaseCoordinator<ParentResult> {
    override func start() {}
}

private final class ChildCoordinator: BaseCoordinator<ChildResult> {
    override func start() {}
}

private final class GrandchildCoordinator: BaseCoordinator<GrandchildResult> {
    override func start() {}
}

// MARK: - Tests

@MainActor
final class BaseCoordinatorChildTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    // MARK: addChild

    func testAddChildRetainsChildAndWiresParent() throws {
        let parent = ParentCoordinator()
        let child = ChildCoordinator()

        try parent.addChild(child)

        XCTAssertEqual(parent.children.count, 1)
        XCTAssertTrue(parent.children.first === child)
        XCTAssertTrue(child.parent === parent)
    }

    func testAddMultipleChildren() throws {
        let parent = ParentCoordinator()
        let child1 = ChildCoordinator()
        let child2 = ChildCoordinator()

        try parent.addChild(child1)
        try parent.addChild(child2)

        XCTAssertEqual(parent.children.count, 2)
    }

    func testAddChildTwiceThrowsDuplicate() throws {
        let parent = ParentCoordinator()
        let child = ChildCoordinator()

        try parent.addChild(child)

        XCTAssertThrowsError(try parent.addChild(child)) { error in
            XCTAssertEqual(error as? CoordinatorError, .duplicateChild)
        }
    }

    func testAddChildAlreadyOwnedByAnotherParentThrows() throws {
        let parentA = ParentCoordinator()
        let parentB = ParentCoordinator()
        let child = ChildCoordinator()

        try parentA.addChild(child)

        XCTAssertThrowsError(try parentB.addChild(child)) { error in
            XCTAssertEqual(error as? CoordinatorError, .alreadyParented)
        }
    }

    // MARK: removeChild

    func testRemoveChildReleasesSpecificChildAndClearsParent() throws {
        let parent = ParentCoordinator()
        let child1 = ChildCoordinator()
        let child2 = ChildCoordinator()

        try parent.addChild(child1)
        try parent.addChild(child2)
        parent.removeChild(child1)

        XCTAssertEqual(parent.children.count, 1)
        XCTAssertTrue(parent.children.first === child2)
        XCTAssertNil(child1.parent)
    }

    func testRemoveChildIsIdempotent() throws {
        let parent = ParentCoordinator()
        let child = ChildCoordinator()

        try parent.addChild(child)
        parent.removeChild(child)
        parent.removeChild(child) // second call is a no-op

        XCTAssertTrue(parent.children.isEmpty)
    }

    // MARK: finish

    func testFinishClearsChildrenAndCancellablesAndCompletesSubject() throws {
        let parent = ParentCoordinator()
        let child1 = ChildCoordinator()
        let child2 = ChildCoordinator()

        try parent.addChild(child1)
        try parent.addChild(child2)

        var subscriptionCompleted = false
        Just("test")
            .delay(for: .seconds(10), scheduler: RunLoop.main)
            .sink { _ in }
            .store(in: &parent.cancellables)

        parent.onFinish
            .sink(receiveCompletion: { _ in
                subscriptionCompleted = true
            }, receiveValue: { _ in })
            .store(in: &cancellables)

        parent.finish(.done, dismiss: false)

        XCTAssertTrue(parent.children.isEmpty)
        XCTAssertTrue(parent.cancellables.isEmpty)
        XCTAssertTrue(subscriptionCompleted)
    }

    func testFinishCascadesIntoGrandchildren() throws {
        let parent = ParentCoordinator()
        let child = ChildCoordinator()
        let grandchild = GrandchildCoordinator()

        try parent.addChild(child)
        try child.addChild(grandchild)

        parent.finish(.done, dismiss: false)

        XCTAssertTrue(parent.children.isEmpty)
        XCTAssertTrue(child.children.isEmpty)
        XCTAssertNil(child.parent)
        XCTAssertNil(grandchild.parent)
    }

    func testChildFinishRemovesItselfFromParent() throws {
        let parent = ParentCoordinator()
        let child = ChildCoordinator()

        try parent.addChild(child)
        XCTAssertEqual(parent.children.count, 1)

        child.finish(.completed, dismiss: false)

        XCTAssertTrue(parent.children.isEmpty)
        XCTAssertNil(child.parent)
    }

    func testFinishWithDismissTrueInvokesNavigationContext() throws {
        let mockNav = MockNavigationContext()
        let coordinator = ChildCoordinator(navigationContext: mockNav)
        var completionFired = false

        coordinator.finish(.completed, dismiss: true, animated: true) {
            completionFired = true
        }

        XCTAssertEqual(mockNav.dismissCallCount, 1)
        XCTAssertEqual(mockNav.dismissAnimatedFlags.first, true)
        XCTAssertTrue(completionFired)
    }

    func testFinishWithDismissFalseDoesNotInvokeNavigationContext() throws {
        let mockNav = MockNavigationContext()
        let coordinator = ChildCoordinator(navigationContext: mockNav)
        var completionFired = false

        coordinator.finish(.completed, dismiss: false) {
            completionFired = true
        }

        XCTAssertEqual(mockNav.dismissCallCount, 0)
        XCTAssertTrue(completionFired)
    }

    func testNoRetainCycleBetweenParentAndChild() throws {
        weak var weakParent: ParentCoordinator?
        weak var weakChild: ChildCoordinator?

        try autoreleasepool {
            let parent = ParentCoordinator()
            let child = ChildCoordinator()
            weakParent = parent
            weakChild = child

            try parent.addChild(child)
            child.finish(.completed, dismiss: false)
        }

        XCTAssertNil(weakParent)
        XCTAssertNil(weakChild)
    }
}
