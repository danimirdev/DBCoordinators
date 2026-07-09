//
//  AppCoordinator.swift
//  UIKitExample
//
//  Builds the tab bar flow: a UIKitTabBarCoordinator owning one child
//  coordinator per tab, each with its own UINavigationController.
//

import UIKit
import Coordinators
import CoordinatorsUIKit

@MainActor
final class AppCoordinator {

    let tabBarController = UITabBarController()

    private let tabCoordinator: UIKitTabBarCoordinator
    private let catalog: CatalogCoordinatorUIKit
    private let settings: SettingsCoordinatorUIKit

    init() {
        let catalogNav = UINavigationController()
        catalogNav.navigationBar.prefersLargeTitles = true
        catalogNav.tabBarItem = UITabBarItem(
            title: "Catalog",
            image: UIImage(systemName: "square.grid.2x2"),
            tag: 0
        )

        let settingsNav = UINavigationController()
        settingsNav.tabBarItem = UITabBarItem(
            title: "Settings",
            image: UIImage(systemName: "gear"),
            tag: 1
        )

        catalog = CatalogCoordinatorUIKit(navigationController: catalogNav)
        settings = SettingsCoordinatorUIKit(navigationController: settingsNav)
        tabCoordinator = UIKitTabBarCoordinator(tabBarController: tabBarController)

        // Children MUST be added in the same order as `viewControllers`.
        tabBarController.viewControllers = [catalogNav, settingsNav]
        try? tabCoordinator.addChild(catalog)
        try? tabCoordinator.addChild(settings)
    }

    func start() {
        catalog.start()
        settings.start()
    }
}
