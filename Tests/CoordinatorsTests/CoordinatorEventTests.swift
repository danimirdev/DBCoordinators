//
//  CoordinatorEventTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Combine
@testable import Coordinators

final class CoordinatorEventTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    // T027: coordinator subscribes to MockScreenModule events and pushes new screen
    func testCoordinatorPushesScreenOnNextEvent() {
        let mockNav = MockNavigationContext()
        let module = MockScreenModule<TestFlowEvent>()
        let sut = TestFlowCoordinator(navigationContext: mockNav, module: module)

        sut.start()
        XCTAssertEqual(mockNav.pushCallCount, 1) // initial screen

        module.onEventSubject.send(.next)
        XCTAssertEqual(mockNav.pushCallCount, 2) // pushed next screen
    }

    // T028: coordinator finishes its flow when screen module emits completion event
    func testCoordinatorFinishesOnCompleteEvent() {
        let mockNav = MockNavigationContext()
        let module = MockScreenModule<TestFlowEvent>()
        let sut = TestFlowCoordinator(navigationContext: mockNav, module: module)
        var receivedResult: TestFlowResult?

        sut.onFinish
            .sink { receivedResult = $0 }
            .store(in: &cancellables)

        sut.start()
        module.onEventSubject.send(.complete)

        XCTAssertEqual(receivedResult, .finished)
    }

    func testCoordinatorFinishesOnCancelEvent() {
        let mockNav = MockNavigationContext()
        let module = MockScreenModule<TestFlowEvent>()
        let sut = TestFlowCoordinator(navigationContext: mockNav, module: module)
        var receivedResult: TestFlowResult?

        sut.onFinish
            .sink { receivedResult = $0 }
            .store(in: &cancellables)

        sut.start()
        module.onEventSubject.send(.cancel)

        XCTAssertEqual(receivedResult, .cancelled)
    }

    // T029: coordinator handles events from multiple screen modules correctly
    func testCoordinatorHandlesMultipleModules() {
        let mockNav = MockNavigationContext()
        let module1 = MockScreenModule<TestFlowEvent>()
        let module2 = MockScreenModule<TestFlowEvent>()
        let sut = TestFlowCoordinator(navigationContext: mockNav, modules: [module1, module2])

        sut.start()
        XCTAssertEqual(mockNav.pushCallCount, 1) // initial screen from module1

        module1.onEventSubject.send(.next)
        XCTAssertEqual(mockNav.pushCallCount, 2)

        module2.onEventSubject.send(.next)
        XCTAssertEqual(mockNav.pushCallCount, 3)
    }

    func testCoordinatorFinishesFromSecondModule() {
        let mockNav = MockNavigationContext()
        let module1 = MockScreenModule<TestFlowEvent>()
        let module2 = MockScreenModule<TestFlowEvent>()
        let sut = TestFlowCoordinator(navigationContext: mockNav, modules: [module1, module2])
        var receivedResult: TestFlowResult?

        sut.onFinish
            .sink { receivedResult = $0 }
            .store(in: &cancellables)

        sut.start()
        module2.onEventSubject.send(.complete)

        XCTAssertEqual(receivedResult, .finished)
    }
}

extension TestFlowResult: Equatable {}
