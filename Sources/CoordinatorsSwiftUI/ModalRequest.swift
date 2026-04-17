//
//  ModalRequest.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import SwiftUI

/// Describes a modal presentation requested by a coordinator.
///
/// `content` is a closure so the view is resolved lazily when SwiftUI presents
/// the modal (matches `contracts/swiftui-adapter.md §5`). `onDismiss` fires when
/// the user or `SwiftUINavigationContext.dismissModal()` tears down the modal.
///
/// `child` optionally retains a child coordinator so its lifetime matches the
/// modal's lifetime (see FR-007 / FR-014).
@MainActor
public struct ModalRequest: Identifiable {

    public let id: UUID
    public let style: ModalStyle
    public let content: () -> AnyView
    public let onDismiss: (() -> Void)?
    public let child: AnyObject?

    public init(
        id: UUID = UUID(),
        style: ModalStyle,
        content: @escaping () -> AnyView,
        onDismiss: (() -> Void)? = nil,
        child: AnyObject? = nil
    ) {
        self.id = id
        self.style = style
        self.content = content
        self.onDismiss = onDismiss
        self.child = child
    }
}
