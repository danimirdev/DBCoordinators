//
//  ModalPresentation.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

/// How a `ModalRequest` should be presented by the `NavigationHost`.
public enum ModalStyle: Sendable {
    case sheet
    case fullScreenCover
}

/// Error returned when a modal presentation cannot be satisfied.
///
/// Implements the spec's reject rule (FR-013): if a modal is already presented,
/// a new request fails with `.alreadyPresented` instead of queuing or replacing.
public enum ModalPresentationError: Error, Equatable, Sendable {
    case alreadyPresented
}
