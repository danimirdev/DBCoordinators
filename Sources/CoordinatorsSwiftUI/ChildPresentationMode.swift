//
//  ChildPresentationMode.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

/// How a child coordinator should host its screens relative to its parent.
///
/// - `sharedStack`: the child pushes onto the parent's `NavigationState.path`.
/// - `modal(style:)`: the child presents a fresh `NavigationState` as a modal
///   (sheet or full-screen cover). Covered by FR-008.
public enum ChildPresentationMode: Sendable {
    case sharedStack
    case modal(style: ModalStyle)
}
