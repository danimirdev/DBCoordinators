//
//  MockScreenModuleTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Combine
import Foundation
@testable import Coordinators

@MainActor
final class MockScreenModuleTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    // MockScreenModule can emit arbitrary events
    func testMockScreenModuleEmitsEvents() {
        let module = MockScreenModule<String>()
        var received: [String] = []

        module.onEventSubject
            .sink { received.append($0) }
            .store(in: &cancellables)

        module.onEventSubject.send("hello")
        module.onEventSubject.send("world")

        XCTAssertEqual(received, ["hello", "world"])
    }

    func testMockScreenModuleProvidesScreen() {
        let customScreen = NSObject()
        let module = MockScreenModule<Int>(screen: customScreen)

        XCTAssertTrue(module.screen === customScreen)
    }

    func testMockScreenModuleDefaultScreen() {
        let module = MockScreenModule<Int>()

        XCTAssertNotNil(module.screen)
    }

    func testCoordinatorProcessesMockModuleIdenticallyToProduction() {
        let mockNav = MockNavigationContext()
        let module = MockScreenModule<TestFlowEvent>()
        let coordinator = TestFlowCoordinator(navigationContext: mockNav, module: module)
        var result: TestFlowResult?

        coordinator.onFinish
            .sink { result = $0 }
            .store(in: &cancellables)

        coordinator.start()
        module.onEventSubject.send(.next)
        module.onEventSubject.send(.complete)

        XCTAssertEqual(mockNav.pushCallCount, 2)
        XCTAssertEqual(result, .finished)
    }
}
