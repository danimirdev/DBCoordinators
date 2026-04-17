//
//  SwiftUITabContainerCoordinator.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import SwiftUI
import Coordinators

/// SwiftUI-friendly tab container. Publish-and-observe via `@Observable`;
/// bind `selectedIndex` to `TabView(selection:)` in consumer code.
///
/// `@Observable` is applied at the subclass level. `selectedIndex` is an
/// ordinary stored property that the macro tracks; other inherited state
/// from `BaseCoordinator` remains untracked (intentional — coordinator
/// lifecycle is not UI-observable state).
@Observable
open class SwiftUITabContainerCoordinator: BaseCoordinator<Void>, TabContainerCoordinator {

    public var selectedIndex: Int = 0

    public override init(navigationContext: NavigationContext? = nil) {
        super.init(navigationContext: navigationContext)
    }

    public func selectedChild() throws -> AnyCoordinator {
        guard selectedIndex >= 0, selectedIndex < children.count else {
            throw CoordinatorError.selectedChildOutOfRange
        }
        return children[selectedIndex]
    }

    open override var presentationIdentity: AnyObject? {
        self
    }
}
