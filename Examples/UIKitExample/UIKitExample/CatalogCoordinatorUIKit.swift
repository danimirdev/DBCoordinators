//
//  CatalogCoordinatorUIKit.swift
//  UIKitExample
//
//  Same decision logic as the SwiftUI CatalogCoordinator, but presenting over
//  a UINavigationController through UIKitNavigationContext. Note the navigation
//  helpers (`push`, `present`, `dismiss`) come free from `AnyCoordinator`.
//

import UIKit
import Combine
import Coordinators
import CoordinatorsUIKit

final class CatalogCoordinatorUIKit: BaseCoordinator<Void> {

    let navigationController: UINavigationController
    private let module = CatalogListModuleUIKit()

    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
        super.init(navigationContext: UIKitNavigationContext(navigationController: navigationController))
    }

    override func start() {
        module.onEventSubject
            .sink { [weak self] event in self?.handle(event) }
            .store(in: &cancellables)
        // Set the root without animation.
        push(module.screen, animated: false)
    }

    private func handle(_ event: CatalogListEvent) {
        switch event {
        case .itemSelected(let id):
            guard let item = CatalogData.item(id: id) else { return }
            push(ItemDetailViewController(item: item))

        case .showAbout:
            let about = AboutViewController(onDone: { [weak self] in self?.dismiss() })
            // Wrap in a nav controller so the modal has its own bar + Done button.
            present(UINavigationController(rootViewController: about))

        case .openDeepLink:
            // Unlike SwiftUI's replacePath (which keeps the root separate),
            // UIKit's setViewControllers replaces the whole stack — so we
            // re-include the list screen as the root of the new stack.
            var stack: [AnyObject] = [module.screen]
            if let first = CatalogData.item(id: "coordinator") {
                stack.append(ItemDetailViewController(item: first))
            }
            if let second = CatalogData.item(id: "screen-module") {
                stack.append(ItemDetailViewController(item: second))
            }
            navigationContext?.replacePath(stack, animated: true)
        }
    }
}
