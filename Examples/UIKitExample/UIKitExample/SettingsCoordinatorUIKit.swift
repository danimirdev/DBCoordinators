//
//  SettingsCoordinatorUIKit.swift
//  UIKitExample
//
//  Second UIKit tab. A trivial one-screen flow so the tab bar has two entries.
//

import UIKit
import Coordinators
import CoordinatorsUIKit

final class SettingsCoordinatorUIKit: BaseCoordinator<Void> {

    let navigationController: UINavigationController

    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
        super.init(navigationContext: UIKitNavigationContext(navigationController: navigationController))
    }

    override func start() {
        push(SettingsViewControllerUIKit(), animated: false)
    }
}

private final class SettingsViewControllerUIKit: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Settings"

        let label = UILabel()
        label.text = "Each tab is its own UINavigationController owned by a child coordinator of the UIKitTabBarCoordinator."
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: guide.topAnchor, constant: 20),
            label.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20)
        ])
    }
}
