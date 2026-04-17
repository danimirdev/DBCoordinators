//
//  ScreenEventRoutingTests.swift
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
    case detail(id: String)
}

private enum ListEvent {
    case itemSelected(id: String)
    case done
}

private struct MockListScreen: View {
    var body: some View { EmptyView() }
}

private final class MockListModule: ScreenModule {
    typealias Event = ListEvent
    // ScreenModule.screen is AnyObject in Core. Wrap a UIHostingController?
    // We don't need it for event routing — use a sentinel AnyObject instead.
    let screen: AnyObject = NSObject()
    let onEventSubject = PassthroughSubject<ListEvent, Never>()
}

@MainActor
private final class RoutingCoordinator: BaseCoordinator<Void> {
    let context: SwiftUINavigationContext
    let module: MockListModule

    init(context: SwiftUINavigationContext, module: MockListModule) {
        self.context = context
        self.module = module
    }

    override func start() {
        MainActor.assumeIsolated {
            module.onEventSubject
                .sink { [weak self] event in
                    MainActor.assumeIsolated {
                        guard let self else { return }
                        switch event {
                        case .itemSelected(let id):
                            self.context.push(Dest.detail(id: id))
                        case .done:
                            self.finish(())
                        }
                    }
                }
                .store(in: &cancellables)
        }
    }
}

@MainActor
final class ScreenEventRoutingTests: XCTestCase {

    // T030 — screen events route to correct destinations
    func testItemSelectedEventPushesDetail() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let module = MockListModule()
        let coordinator = RoutingCoordinator(context: ctx, module: module)
        coordinator.start()

        module.onEventSubject.send(.itemSelected(id: "abc"))

        XCTAssertEqual(state.path, [AnyNavigationDestination(Dest.detail(id: "abc"))])
    }

    func testDoneEventFinishesCoordinatorWithoutPush() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let module = MockListModule()
        let coordinator = RoutingCoordinator(context: ctx, module: module)
        coordinator.start()

        module.onEventSubject.send(.done)

        XCTAssertTrue(state.path.isEmpty)
    }
}

@MainActor
final class ScreenPreviewabilityTests: XCTestCase {

    // T031 — a screen can be instantiated with a stubbed event sink, no coordinator needed
    func testModuleCanEmitEventsWithoutCoordinator() {
        let module = MockListModule()
        var received: ListEvent?
        let cancellable = module.onEventSubject.sink { received = $0 }

        module.onEventSubject.send(.done)

        if case .done = received {
            // OK
        } else {
            XCTFail("Expected .done event")
        }
        cancellable.cancel()
    }
}
