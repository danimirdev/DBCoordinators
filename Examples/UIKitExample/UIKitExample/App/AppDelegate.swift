//
//  AppDelegate.swift
//  UIKitExample
//
//  Classic AppDelegate lifecycle (no scene manifest). The window's root is a
//  UITabBarController driven by a UIKitTabBarCoordinator — see AppCoordinator.
//

import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    // Retains the coordinator tree for the app's lifetime — coordinators must
    // stay alive while their UI is on screen.
    private var appCoordinator: AppCoordinator?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let coordinator = AppCoordinator()
        window.rootViewController = coordinator.tabBarController
        window.makeKeyAndVisible()

        self.window = window
        self.appCoordinator = coordinator
        coordinator.start()
        return true
    }
}
