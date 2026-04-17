//
//  NavigationDestination.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

/// Marker protocol identifying a screen inside a coordinator-driven SwiftUI flow.
///
/// Conformers are plain values carrying whatever data the destination needs to
/// render. Identity is value-based: `Hashable` is the sole contract in v1 —
/// `Identifiable` and `Codable` are explicitly deferred (see FR-012, spec §Clarifications).
public protocol NavigationDestination: Hashable, Sendable {}
