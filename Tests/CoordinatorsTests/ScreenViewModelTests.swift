//
//  ScreenViewModelTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
@testable import Coordinators

private enum TestInteraction: Sendable {
    case tap
    case swipe
}

private enum TestViewModelEvent {
    case navigateNext
}

private final class TestViewModel: ScreenViewModel {
    typealias ViewModelEvent = TestViewModelEvent
    typealias UIInteractionEvent = TestInteraction

    private(set) var receivedEvents: [ViewEvent<TestInteraction>] = []

    func onViewEvent(_ event: ViewEvent<TestInteraction>) async {
        receivedEvents.append(event)
    }
}

final class ScreenViewModelTests: XCTestCase {

    func testOnViewEventReceivesScreenOnLoad() async {
        let viewModel = TestViewModel()

        await viewModel.onViewEvent(.screen(.onLoad))

        XCTAssertEqual(viewModel.receivedEvents.count, 1)
        guard case .screen(.onLoad) = viewModel.receivedEvents.first else {
            return XCTFail("Expected .screen(.onLoad)")
        }
    }

    func testOnViewEventReceivesScreenOnAppear() async {
        let viewModel = TestViewModel()

        await viewModel.onViewEvent(.screen(.onAppear))

        XCTAssertEqual(viewModel.receivedEvents.count, 1)
        guard case .screen(.onAppear) = viewModel.receivedEvents.first else {
            return XCTFail("Expected .screen(.onAppear)")
        }
    }

    func testOnViewEventReceivesInteraction() async {
        let viewModel = TestViewModel()

        await viewModel.onViewEvent(.interaction(.tap))

        XCTAssertEqual(viewModel.receivedEvents.count, 1)
        guard case .interaction(.tap) = viewModel.receivedEvents.first else {
            return XCTFail("Expected .interaction(.tap)")
        }
    }

    func testOnViewEventReceivesMultipleEvents() async {
        let viewModel = TestViewModel()

        await viewModel.onViewEvent(.screen(.onLoad))
        await viewModel.onViewEvent(.interaction(.swipe))
        await viewModel.onViewEvent(.screen(.onAppear))

        XCTAssertEqual(viewModel.receivedEvents.count, 3)
    }
}
