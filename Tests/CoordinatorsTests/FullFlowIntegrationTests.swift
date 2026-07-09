//
//  FullFlowIntegrationTests.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import XCTest
import Combine
import Foundation
@testable import Coordinators

// MARK: - Integration Test Coordinators

private enum AppResult {
    case completed
}

private enum AuthResult: Equatable {
    case loggedIn
    case cancelled
}

private final class IntegrationAppCoordinator: BaseCoordinator<AppResult> {
    private(set) var didShowHome = false
    let authModule: MockScreenModule<AuthResult>

    init(navigationContext: NavigationContext, authModule: MockScreenModule<AuthResult>) {
        self.authModule = authModule
        super.init(navigationContext: navigationContext)
    }

    override func start() {
        let authCoordinator = IntegrationAuthCoordinator(
            navigationContext: navigationContext!,
            module: authModule
        )

        authCoordinator.onFinish
            .sink { [weak self] result in
                guard let self else { return }
                self.removeChild(authCoordinator)
                switch result {
                case .loggedIn:
                    self.didShowHome = true
                case .cancelled:
                    break
                }
            }
            .store(in: &cancellables)

        try? addChild(authCoordinator)
        authCoordinator.start()
    }
}

private final class IntegrationAuthCoordinator: BaseCoordinator<AuthResult> {
    private let module: MockScreenModule<AuthResult>

    init(navigationContext: NavigationContext, module: MockScreenModule<AuthResult>) {
        self.module = module
        super.init(navigationContext: navigationContext)
    }

    override func start() {
        module.onEventSubject
            .sink { [weak self] event in
                self?.finish(event, dismiss: false)
            }
            .store(in: &cancellables)

        navigationContext?.push(module.screen, animated: true)
    }
}

// MARK: - Tests

@MainActor
final class FullFlowIntegrationTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    func testFullFlowStartEventChildFinishParentNavigation() {
        let mockNav = MockNavigationContext()
        let authModule = MockScreenModule<AuthResult>()
        let appCoordinator = IntegrationAppCoordinator(
            navigationContext: mockNav,
            authModule: authModule
        )

        appCoordinator.start()
        XCTAssertEqual(mockNav.pushCallCount, 1)
        XCTAssertEqual(appCoordinator.children.count, 1)

        authModule.onEventSubject.send(.loggedIn)

        XCTAssertTrue(appCoordinator.didShowHome)
        XCTAssertTrue(appCoordinator.children.isEmpty)
    }

    func testFullFlowCancellation() {
        let mockNav = MockNavigationContext()
        let authModule = MockScreenModule<AuthResult>()
        let appCoordinator = IntegrationAppCoordinator(
            navigationContext: mockNav,
            authModule: authModule
        )

        appCoordinator.start()
        authModule.onEventSubject.send(.cancelled)

        XCTAssertFalse(appCoordinator.didShowHome)
        XCTAssertTrue(appCoordinator.children.isEmpty)
    }

    func testFullFlowNoRetainCycles() {
        weak var weakApp: IntegrationAppCoordinator?

        autoreleasepool {
            let mockNav = MockNavigationContext()
            let authModule = MockScreenModule<AuthResult>()
            let appCoordinator = IntegrationAppCoordinator(
                navigationContext: mockNav,
                authModule: authModule
            )
            weakApp = appCoordinator

            appCoordinator.start()
            authModule.onEventSubject.send(.loggedIn)
        }

        XCTAssertNil(weakApp)
    }

    // End-to-end: tab container at root, modal child on selected tab,
    // findTop() returns the modal, finish(dismiss: true) cleans sub-tree.
    func testEndToEndTabPlusModalDeepLink() throws {
        final class TabCoord: BaseCoordinator<Void>, TabContainerCoordinator {
            var _selectedIndex = 0
            override var presentationIdentity: AnyObject? { self }
            var selectedIndex: Int { _selectedIndex }
            func selectedChild() throws -> AnyCoordinator {
                guard _selectedIndex >= 0, _selectedIndex < children.count else {
                    throw CoordinatorError.selectedChildOutOfRange
                }
                return children[_selectedIndex]
            }
        }
        final class TabChild: BaseCoordinator<Void> {}
        final class ModalLeaf: BaseCoordinator<Void> {
            let screen = NSObject()
            override var presentationIdentity: AnyObject? { screen }
        }

        let rootNav = MockNavigationContext()
        let tab = TabCoord(navigationContext: rootNav)
        let tab0 = TabChild(navigationContext: MockNavigationContext())
        let tab1 = TabChild(navigationContext: MockNavigationContext())
        try tab.addChild(tab0)
        try tab.addChild(tab1)

        tab._selectedIndex = 1
        let modal = ModalLeaf(navigationContext: MockNavigationContext())
        try tab1.addChild(modal)
        let tab1Nav = tab1.navigationContext as! MockNavigationContext
        tab1Nav.presentedChild = modal.screen

        XCTAssertTrue(tab.findTop() === modal)

        modal.finish((), dismiss: true)

        XCTAssertTrue(tab1.children.isEmpty)
        XCTAssertEqual(tab.children.count, 2, "tab children should not be disturbed")
    }
}
