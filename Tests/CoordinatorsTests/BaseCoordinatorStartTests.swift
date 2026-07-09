//
//  BaseCoordinatorStartTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Combine
@testable import Coordinators

// MARK: - Test Helpers

private enum TestResult {
    case success
    case cancelled
}

private final class StartTestCoordinator: BaseCoordinator<TestResult> {
    private(set) var startCallCount = 0

    override func start() {
        startCallCount += 1
        let screen = NSObject()
        navigationContext?.push(screen, animated: true)
    }
}

// MARK: - Tests

@MainActor
final class BaseCoordinatorStartTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    func testStartPushesInitialScreen() {
        let mockNav = MockNavigationContext()
        let sut = StartTestCoordinator(navigationContext: mockNav)

        sut.start()

        XCTAssertEqual(mockNav.pushCallCount, 1)
        XCTAssertEqual(sut.startCallCount, 1)
    }

    func testStartCalledTwiceStillPushes() {
        let mockNav = MockNavigationContext()
        let sut = StartTestCoordinator(navigationContext: mockNav)

        sut.start()
        sut.start()

        XCTAssertEqual(sut.startCallCount, 2)
        XCTAssertEqual(mockNav.pushCallCount, 2)
    }

    func testOnFinishEmitsResultWhenFinishCalled() {
        let sut = StartTestCoordinator(navigationContext: MockNavigationContext())
        var receivedResult: TestResult?

        sut.onFinish
            .sink { receivedResult = $0 }
            .store(in: &cancellables)

        sut.start()
        sut.finish(.success, dismiss: false)

        XCTAssertNotNil(receivedResult)
        guard case .success = receivedResult else {
            return XCTFail("Expected .success result")
        }
    }

    func testOnFinishEmitsCancelledResult() {
        let sut = StartTestCoordinator(navigationContext: MockNavigationContext())
        var receivedResult: TestResult?

        sut.onFinish
            .sink { receivedResult = $0 }
            .store(in: &cancellables)

        sut.start()
        sut.finish(.cancelled, dismiss: false)

        guard case .cancelled = receivedResult else {
            return XCTFail("Expected .cancelled result")
        }
    }
}
