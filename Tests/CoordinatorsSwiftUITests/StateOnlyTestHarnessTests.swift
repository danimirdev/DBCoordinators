//
//  StateOnlyTestHarnessTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
import Combine
import Coordinators
@testable import CoordinatorsSwiftUI

private enum Dest: NavigationDestination {
    case list
    case detail(id: String)
}

private enum ListEvent {
    case selected(id: String)
}

@MainActor
final class StateOnlyTestHarnessTests: XCTestCase {

    // T034 — mirror quickstart §10: drive a coordinator, assert via state only
    func testCoordinatorPushesDetailOnSelection() {
        let state = NavigationState(root: Dest.list)
        let registry = DestinationRegistry()
        let ctx = SwiftUINavigationContext(state: state, registry: registry)

        let subject = PassthroughSubject<ListEvent, Never>()
        var cancellables = Set<AnyCancellable>()
        subject
            .sink { event in
                if case .selected(let id) = event {
                    ctx.push(Dest.detail(id: id))
                }
            }
            .store(in: &cancellables)

        subject.send(.selected(id: "abc"))

        XCTAssertEqual(state.path.last, AnyNavigationDestination(Dest.detail(id: "abc")))
    }
}
