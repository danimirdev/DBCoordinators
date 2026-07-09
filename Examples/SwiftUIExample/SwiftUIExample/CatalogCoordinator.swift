//
//  CatalogCoordinator.swift
//  SwiftUIExample
//
//  Drives the catalog tab: owns its NavigationState/registry/context, wires
//  the list module's events to navigation, and presents the About sheet.
//

import SwiftUI
import Combine
import Coordinators
import CoordinatorsSwiftUI

@MainActor
final class CatalogCoordinator: BaseCoordinator<Void> {

    // Presentation state for this flow. `NavigationHost` renders `state`;
    // `context` mutates it.
    let state: NavigationState
    let registry: DestinationRegistry
    let context: SwiftUINavigationContext

    private let listModule = CatalogListModule()

    init() {
        state = NavigationState(root: CatalogDestination.list)
        registry = DestinationRegistry()
        context = SwiftUINavigationContext(state: state, registry: registry)
        super.init()
        registerDestinations()
    }

    /// Map each typed destination to a view. The list view is handed the
    /// module's subject so its button taps become coordinator events.
    private func registerDestinations() {
        registry.register(CatalogDestination.self) { [listModule] destination in
            switch destination {
            case .list:
                CatalogListView(events: listModule.onEventSubject)
            case .detail(let id):
                CatalogDetailView(item: CatalogData.item(id: id))
            }
        }
    }

    override func start() {
        listModule.onEventSubject
            .sink { [weak self] event in self?.handle(event) }
            .store(in: &cancellables)
    }

    private func handle(_ event: CatalogListEvent) {
        switch event {
        case .itemSelected(let id):
            context.push(CatalogDestination.detail(id: id))
        case .showAbout:
            presentAbout()
        case .openDeepLink:
            // Atomic stack replacement → one animated transition.
            context.replacePath([
                CatalogDestination.detail(id: "coordinator"),
                CatalogDestination.detail(id: "screen-module")
            ])
        }
    }

    private func presentAbout() {
        let request = ModalRequest(style: .sheet) { [weak self] in
            AnyView(AboutView(onClose: { self?.context.dismissModal() }))
        }
        // present returns .failure(.alreadyPresented) if a modal is already up.
        _ = context.present(request)
    }
}
