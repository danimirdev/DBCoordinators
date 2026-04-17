//
//  NavigationBarConfiguration.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

/// Declarative description of navigation bar appearance.
///
/// Items are typed as `AnyObject` in the Core target to avoid UIKit dependency.
/// The `CoordinatorsUIKit` target provides an extension on `UIViewController`
/// to apply this configuration with concrete `UIBarButtonItem` and `UIView` instances.
public struct NavigationBarConfiguration {
    public let leadingItems: [AnyObject]
    public let trailingItems: [AnyObject]
    public let titleView: AnyObject?

    public init(
        leadingItems: [AnyObject] = [],
        trailingItems: [AnyObject] = [],
        titleView: AnyObject? = nil
    ) {
        self.leadingItems = leadingItems
        self.trailingItems = trailingItems
        self.titleView = titleView
    }
}
