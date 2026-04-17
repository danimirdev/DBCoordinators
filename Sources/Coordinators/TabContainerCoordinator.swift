//
//  TabContainerCoordinator.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

/// A coordinator that owns tab-style children.
///
/// `findTop()` honors this protocol by recursing into the child at
/// `selectedIndex` (the user-selected tab) before falling back to
/// the last-added child.
public protocol TabContainerCoordinator: AnyCoordinator {

    /// Index of the user-selected tab.
    var selectedIndex: Int { get }

    /// Returns the child coordinator currently selected by the tab
    /// controller.
    ///
    /// - Throws: `CoordinatorError.selectedChildOutOfRange` if
    ///   `selectedIndex` is outside `[0, children.count)`;
    ///   `CoordinatorError.invalidChildCount` if the driver reports a
    ///   tab-count / child-count mismatch.
    func selectedChild() throws -> AnyCoordinator
}
