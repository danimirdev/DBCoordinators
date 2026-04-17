//
//  CoordinatorError.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

/// Typed errors surfaced by coordinator hierarchy operations.
public enum CoordinatorError: Error, Equatable {
    /// `addChild` called twice with the same child.
    case duplicateChild
    /// `addChild` called with a child already owned by another parent.
    case alreadyParented
    /// Operation requires a parent but `parent` is `nil`.
    case missingParent
    /// Tab container's `children.count` differs from the driver's tab count.
    case invalidChildCount
    /// Tab container's `selectedIndex` falls outside `[0, children.count)`.
    /// Includes the empty-children case.
    case selectedChildOutOfRange
    /// Tab container's selected child is not present in `children` (stale
    /// reference — indicates a bug in tab bookkeeping).
    case selectedChildNotFound
}
