//
//  SettingsCoordinator.swift
//  SwiftUIExample
//
//  The second tab. A minimal flow (root → info) showing that each tab owns an
//  independent coordinator + navigation stack.
//

import SwiftUI
import Combine
import Coordinators
import CoordinatorsSwiftUI

enum SettingsEvent {
    case showInfo
}

final class SettingsModule: ScreenModule {
    typealias Event = SettingsEvent
    let screen: AnyObject = NSObject()
    let onEventSubject = PassthroughSubject<SettingsEvent, Never>()
}

struct SettingsRootView: View {
    let events: PassthroughSubject<SettingsEvent, Never>
    @State private var analyticsEnabled = false

    var body: some View {
        List {
            Section("Preferences") {
                Toggle("Enable analytics", isOn: $analyticsEnabled)
            }
            Section {
                Button("How the tab flow works") {
                    events.send(.showInfo)
                }
            }
        }
        .navigationTitle("Settings")
    }
}

struct SettingsInfoView: View {
    var body: some View {
        List {
            Section {
                Text("The tab container is a `SwiftUITabContainerCoordinator`. Each tab is a child coordinator with its own `NavigationHost`, so pushing here never affects the Catalog tab.")
            }
        }
        .navigationTitle("Tab Flow")
        .navigationBarTitleDisplayMode(.inline)
    }
}

@MainActor
final class SettingsCoordinator: BaseCoordinator<Void> {

    let state: NavigationState
    let registry: DestinationRegistry
    let context: SwiftUINavigationContext

    private let module = SettingsModule()

    init() {
        state = NavigationState(root: SettingsDestination.root)
        registry = DestinationRegistry()
        context = SwiftUINavigationContext(state: state, registry: registry)
        super.init()
        registerDestinations()
    }

    private func registerDestinations() {
        registry.register(SettingsDestination.self) { [module] destination in
            switch destination {
            case .root:
                SettingsRootView(events: module.onEventSubject)
            case .info:
                SettingsInfoView()
            }
        }
    }

    override func start() {
        module.onEventSubject
            .sink { [weak self] event in
                switch event {
                case .showInfo:
                    self?.context.push(SettingsDestination.info)
                }
            }
            .store(in: &cancellables)
    }
}
