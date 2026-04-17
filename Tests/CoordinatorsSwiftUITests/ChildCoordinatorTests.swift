//
//  ChildCoordinatorTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
import SwiftUI
import Combine
import Coordinators
@testable import CoordinatorsSwiftUI

private enum Dest: NavigationDestination {
    case root
    case childScreen
}

private enum ChildResult {
    case completed
    case cancelled
}

@MainActor
private final class ChildCoordinator: BaseCoordinator<ChildResult> {

    let context: SwiftUINavigationContext

    init(context: SwiftUINavigationContext) {
        self.context = context
    }

    override func start() {
        MainActor.assumeIsolated {
            context.push(Dest.childScreen)
        }
    }
}

@MainActor
final class ChildCoordinatorSharedStackTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    // T023 — parent starts child sharing the stack
    func testStartChildAddsItToChildren() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let child = ChildCoordinator(context: ctx)

        ctx.addChild(child)
        child.start()

        XCTAssertEqual(state.children.count, 1)
        XCTAssertTrue(state.children.contains { $0 === child })
    }

    func testChildPushPropagatesToSharedStack() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let child = ChildCoordinator(context: ctx)

        ctx.addChild(child)
        child.start()

        XCTAssertEqual(state.path.count, 1)
        XCTAssertEqual(state.path.last, AnyNavigationDestination(Dest.childScreen))
    }

    func testChildFinishEmitsResultAndCanBeRemoved() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let child = ChildCoordinator(context: ctx)
        var receivedResult: ChildResult?

        child.onFinish
            .sink { [weak child] result in
                receivedResult = result
                guard let child else { return }
                ctx.removeChild(child)
            }
            .store(in: &cancellables)

        ctx.addChild(child)
        child.start()
        child.finish(.completed)

        XCTAssertEqual(receivedResult, .completed)
        XCTAssertTrue(state.children.isEmpty)
    }
}

@MainActor
final class ChildCoordinatorModalStackTests: XCTestCase {

    // T024 — child presented as modal with its own inner state
    func testChildAsModalCreatesInnerStateAndRegistersActiveModal() {
        let parentState = NavigationState(root: Dest.root)
        let parentCtx = SwiftUINavigationContext(state: parentState, registry: DestinationRegistry())
        let innerState = NavigationState(root: Dest.childScreen)
        let child = ChildCoordinator(context: SwiftUINavigationContext(state: innerState, registry: DestinationRegistry()))

        let request = ModalRequest(
            style: .sheet,
            content: { AnyView(EmptyView()) },
            onDismiss: { parentCtx.removeChild(child) },
            child: child
        )
        parentCtx.addChild(child)
        _ = parentCtx.present(request)

        XCTAssertNotNil(parentState.activeModal)
        XCTAssertTrue(parentState.children.contains { $0 === child })
    }

    func testDismissModalRemovesChildAndClearsActiveModal() {
        let parentState = NavigationState(root: Dest.root)
        let parentCtx = SwiftUINavigationContext(state: parentState, registry: DestinationRegistry())
        let innerState = NavigationState(root: Dest.childScreen)
        let child = ChildCoordinator(context: SwiftUINavigationContext(state: innerState, registry: DestinationRegistry()))

        let request = ModalRequest(
            style: .sheet,
            content: { AnyView(EmptyView()) },
            onDismiss: { parentCtx.removeChild(child) },
            child: child
        )
        parentCtx.addChild(child)
        _ = parentCtx.present(request)
        parentCtx.dismissModal()

        XCTAssertNil(parentState.activeModal)
        XCTAssertTrue(parentState.children.isEmpty)
    }
}

@MainActor
final class ChildCoordinatorMemoryTests: XCTestCase {

    // T025 — verify no retain cycles: after finish + remove, child deallocates
    func testChildDeallocatesAfterFinishAndRemoval() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())

        weak var weakChild: ChildCoordinator?
        autoreleasepool {
            let child = ChildCoordinator(context: ctx)
            weakChild = child
            ctx.addChild(child)
            child.start()
            child.finish(.cancelled)
            ctx.removeChild(child)
        }

        XCTAssertNil(weakChild, "Child must deallocate after finish + removal")
    }
}
