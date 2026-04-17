//
//  NavigationHost.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//
//  Depends only on SwiftUI + Coordinators Core. Must not import UIKit (FR-002).

import SwiftUI
import OSLog

/// SwiftUI view that renders a coordinator-driven flow.
///
/// Mounts a `NavigationStack` bound to `NavigationState.path`, registers the
/// destinations from `DestinationRegistry`, and binds `.sheet(item:)` /
/// `.fullScreenCover(item:)` to `NavigationState.activeModal` based on its
/// `ModalStyle`. Duplicate mounts of the same state are rejected (FR-017).
@MainActor
public struct NavigationHost: View {

    @State private var state: NavigationState
    private let registry: DestinationRegistry
    private let viewMountID = UUID()

    public init(state: NavigationState, registry: DestinationRegistry) {
        self._state = State(initialValue: state)
        self.registry = registry
    }

    public var body: some View {
        if isDuplicateMount {
            EmptyView()
                .onAppear {
                    Self.logger.error("NavigationHost duplicate mount rejected for state \(ObjectIdentifier(state).hashValue, privacy: .public)")
                }
        } else {
            NavigationStack(path: pathBinding) {
                rootView
                    .navigationDestination(for: AnyNavigationDestination.self) { destination in
                        registry.resolve(destination.base) ?? AnyView(EmptyView())
                    }
            }
            .sheet(item: sheetBinding, onDismiss: handleUserDismiss) { request in
                request.content()
            }
            .modifier(FullScreenCoverModifier(binding: fullScreenBinding, onDismiss: handleUserDismiss))
            .onAppear { claimMountIfNeeded() }
        }
    }

    // MARK: - Mount guard (FR-017)

    private static let logger = Logger(subsystem: "DBCoordinators.SwiftUI", category: "mount")

    private var isDuplicateMount: Bool {
        if let existing = state.mountToken, existing != viewMountID {
            #if DEBUG
            assertionFailure("NavigationHost mounted twice for the same NavigationState instance.")
            #endif
            return true
        }
        return false
    }

    private func claimMountIfNeeded() {
        if state.mountToken == nil {
            state.mountToken = viewMountID
        }
    }

    // MARK: - Bindings

    private var pathBinding: Binding<[AnyNavigationDestination]> {
        Binding(
            get: { state.path },
            set: { state.setPath($0) }
        )
    }

    private var sheetBinding: Binding<ModalRequest?> {
        Binding(
            get: {
                guard let modal = state.activeModal, modal.style == .sheet else { return nil }
                return modal
            },
            set: { newValue in
                if newValue == nil, state.activeModal?.style == .sheet {
                    let previous = state.clearActiveModal()
                    previous?.onDismiss?()
                }
            }
        )
    }

    private var fullScreenBinding: Binding<ModalRequest?> {
        Binding(
            get: {
                guard let modal = state.activeModal, modal.style == .fullScreenCover else { return nil }
                return modal
            },
            set: { newValue in
                if newValue == nil, state.activeModal?.style == .fullScreenCover {
                    let previous = state.clearActiveModal()
                    previous?.onDismiss?()
                }
            }
        )
    }

    private func handleUserDismiss() {
        // Placeholder for future scene-restoration hooks.
        // The `onDismiss` callback fires from the binding setter above so it
        // runs whether dismissal came from the user gesture or a programmatic
        // `SwiftUINavigationContext.dismissModal()` call.
    }

    @ViewBuilder
    private var rootView: some View {
        if let view = registry.resolve(state.rootDestination.base) {
            view
        } else {
            EmptyView()
        }
    }
}

/// Applies `.fullScreenCover` on platforms that support it (iOS, tvOS, watchOS).
/// On macOS `.fullScreenCover` is unavailable, so the modifier is a no-op.
private struct FullScreenCoverModifier: ViewModifier {
    let binding: Binding<ModalRequest?>
    let onDismiss: () -> Void

    func body(content: Content) -> some View {
        #if os(iOS) || os(tvOS) || os(watchOS)
        content.fullScreenCover(item: binding, onDismiss: onDismiss) { request in
            request.content()
        }
        #else
        content
        #endif
    }
}
