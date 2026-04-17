//
//  TestFlowCoordinator.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Combine
import Foundation
@testable import Coordinators

enum TestFlowEvent {
    case next
    case complete
    case cancel
}

enum TestFlowResult {
    case finished
    case cancelled
}

/// A concrete coordinator subclass used in tests to demonstrate
/// the ScreenModule event subscription pattern.
final class TestFlowCoordinator: BaseCoordinator<TestFlowResult> {
    private let modules: [MockScreenModule<TestFlowEvent>]
    private(set) var navigatedScreenCount = 0

    init(navigationContext: NavigationContext, modules: [MockScreenModule<TestFlowEvent>]) {
        self.modules = modules
        super.init(navigationContext: navigationContext)
    }

    convenience init(navigationContext: NavigationContext, module: MockScreenModule<TestFlowEvent>) {
        self.init(navigationContext: navigationContext, modules: [module])
    }

    override func start() {
        for module in modules {
            module.onEventSubject
                .sink { [weak self] event in
                    self?.handleEvent(event)
                }
                .store(in: &cancellables)
        }

        if let firstModule = modules.first {
            navigationContext?.push(firstModule.screen, animated: true)
            navigatedScreenCount += 1
        }
    }

    private func handleEvent(_ event: TestFlowEvent) {
        switch event {
        case .next:
            let nextScreen = NSObject()
            navigationContext?.push(nextScreen, animated: true)
            navigatedScreenCount += 1
        case .complete:
            finish(.finished, dismiss: false)
        case .cancel:
            finish(.cancelled, dismiss: false)
        }
    }
}
