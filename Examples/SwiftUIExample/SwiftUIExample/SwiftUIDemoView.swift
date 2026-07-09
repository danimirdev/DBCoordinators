//
//  SwiftUIDemoView.swift
//  SwiftUIExample
//
//  Assembles the SwiftUI demo: a tab container coordinator with two child
//  coordinators, each rendered by its own NavigationHost.
//

import SwiftUI
import Coordinators
import CoordinatorsSwiftUI

/// Owns the coordinator graph for the lifetime of the demo view. Coordinators
/// MUST be retained while their UI is on screen — this is the single most
/// common mistake when adopting the pattern, so it lives in an @Observable
/// model held by `@State`, not created inline in `body`.
@MainActor
@Observable
final class SwiftUIDemoModel {
    let tabCoordinator = SwiftUITabContainerCoordinator()
    let catalog = CatalogCoordinator()
    let settings = SettingsCoordinator()

    private var started = false

    func start() {
        guard !started else { return }
        started = true
        try? tabCoordinator.addChild(catalog)
        try? tabCoordinator.addChild(settings)
        catalog.start()
        settings.start()
    }
}

struct SwiftUIDemoView: View {
    @State private var model = SwiftUIDemoModel()

    var body: some View {
        @Bindable var tab = model.tabCoordinator
        TabView(selection: $tab.selectedIndex) {
            NavigationHost(state: model.catalog.state, registry: model.catalog.registry)
                .tabItem { Label("Catalog", systemImage: "square.grid.2x2") }
                .tag(0)

            NavigationHost(state: model.settings.state, registry: model.settings.registry)
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(1)
        }
        .onAppear { model.start() }
    }
}
