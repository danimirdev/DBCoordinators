//
//  CatalogModules.swift
//  SwiftUIExample
//
//  ScreenModules + the SwiftUI views that emit their events. Views own no
//  navigation logic — they push events into a Combine subject and the
//  coordinator decides what happens (see CatalogCoordinator).
//

import SwiftUI
import Combine
import Coordinators

// MARK: - Events

enum CatalogListEvent {
    case itemSelected(id: String)
    case showAbout
    case openDeepLink
}

// MARK: - ScreenModule

/// Pairs the catalog list screen with its typed event stream. `screen` is a
/// sentinel here because the SwiftUI view is a value type built lazily by the
/// registry; only the event stream matters to the coordinator.
final class CatalogListModule: ScreenModule {
    typealias Event = CatalogListEvent
    let screen: AnyObject = NSObject()
    let onEventSubject = PassthroughSubject<CatalogListEvent, Never>()
}

// MARK: - Views

struct CatalogListView: View {
    let events: PassthroughSubject<CatalogListEvent, Never>

    var body: some View {
        List {
            Section {
                ForEach(CatalogData.items) { item in
                    Button {
                        events.send(.itemSelected(id: item.id))
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name).font(.headline)
                            Text(item.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Concepts")
            }

            Section {
                Button("Open deep link (list → detail → detail)") {
                    events.send(.openDeepLink)
                }
            } footer: {
                Text("Uses `SwiftUINavigationContext.replacePath(_:)` — a single animated transition.")
            }
        }
        .navigationTitle("Catalog")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    events.send(.showAbout)
                } label: {
                    Image(systemName: "info.circle")
                }
                .accessibilityLabel("About")
            }
        }
    }
}

struct CatalogDetailView: View {
    let item: CatalogItem?

    var body: some View {
        Group {
            if let item {
                List {
                    Section {
                        Text(item.detail)
                    } header: {
                        Text(item.subtitle)
                    }
                }
                .navigationTitle(item.name)
            } else {
                ContentUnavailableView("Unknown item", systemImage: "questionmark.folder")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutView: View {
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "point.3.filled.connected.trianglepath.dotted")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)
                Text("DBCoordinators")
                    .font(.title.bold())
                Text("Presented as a `.sheet` modal via `ModalRequest`. The coordinator owns dismissal through `SwiftUINavigationContext.dismissModal()`.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onClose)
                }
            }
        }
    }
}
