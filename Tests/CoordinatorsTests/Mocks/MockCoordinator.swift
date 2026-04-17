//
//  MockCoordinator.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Combine
@testable import Coordinators

final class MockCoordinator<Result>: BaseCoordinator<Result> {
    private(set) var startCallCount = 0
    private(set) var didStart = false

    override func start() {
        startCallCount += 1
        didStart = true
    }
}
