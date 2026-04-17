//
//  BaseCoordinator.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Combine

/// Base class for coordinators providing parent/child management, cancellable
/// storage, and typed result emission with cascading cleanup.
///
/// Subclass `BaseCoordinator` and override `start()` to implement your
/// navigation flow. Call `finish(_:)` when the flow completes to emit the
/// result, clean up children recursively, and (by default) dismiss the
/// coordinator's navigation context.
open class BaseCoordinator<Result>: Coordinator {

    /// Owning parent. Weak to avoid retain cycles; `nil` when the
    /// coordinator is the root or not yet added.
    public weak var parent: AnyCoordinator?

    /// Active children in insertion order.
    public private(set) var children: [AnyCoordinator] = []

    /// Optional navigation context — stored so ergonomic helpers
    /// (`push`, `present`, `dismiss`, …) and `findTop()` can reach it.
    public var navigationContext: NavigationContext?

    /// Storage for Combine subscriptions. Cancelled automatically on `finish(_:)`.
    public var cancellables = Set<AnyCancellable>()

    /// Identity used by `findTop()` to cross modal boundaries. Default `nil`;
    /// subclasses presented modally override (see `UIKitTabBarCoordinator`,
    /// `SwiftUITabContainerCoordinator`).
    open var presentationIdentity: AnyObject? { nil }

    /// Publisher that emits the coordinator's result when it finishes.
    /// Completes immediately after emitting a single value.
    public let onFinish = PassthroughSubject<Result, Never>()

    public init(navigationContext: NavigationContext? = nil) {
        self.navigationContext = navigationContext
    }

    /// Override point — subclasses implement their navigation flow here.
    open func start() {}

    /// Emits the result, recursively cleans children, cancels subscriptions,
    /// removes self from parent, and (by default) dismisses the navigation
    /// context.
    ///
    /// - Parameters:
    ///   - result: Value emitted on `onFinish`.
    ///   - dismiss: When `true` (default), asks `navigationContext` to
    ///     dismiss its presentation. Tab-child coordinators MUST pass
    ///     `false` — dismissal would remove the tab.
    ///   - animated: Dismissal animation flag (ignored if `dismiss == false`).
    ///   - completion: Fired after dismissal (or synchronously if
    ///     `dismiss == false`).
    public func finish(
        _ result: Result,
        dismiss: Bool = true,
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        // 1. Recursively clean grandchildren first.
        for child in children {
            if let baseChild = child as? BaseCoordinatorCleanable {
                baseChild.cleanForParentFinish()
            }
        }

        // 2. Emit the result and complete the subject.
        onFinish.send(result)
        onFinish.send(completion: .finished)

        // 3. Clear local state.
        cancellables.removeAll()
        children.removeAll()

        // 4. Remove self from parent.
        if let parent = parent as? BaseCoordinatorCleanable {
            parent.detachChild(self)
        }
        parent = nil

        // 5. Optionally dismiss the navigation context.
        if dismiss, let context = navigationContext {
            context.dismiss(animated: animated, completion: completion)
        } else {
            completion?()
        }
    }

    /// Retains a child coordinator and sets its `parent` to `self`.
    ///
    /// - Throws: `CoordinatorError.duplicateChild` if the same child is
    ///   added twice; `CoordinatorError.alreadyParented` if the child is
    ///   already owned by a different parent.
    public func addChild(_ coordinator: AnyCoordinator) throws {
        if children.contains(where: { $0 === coordinator }) {
            throw CoordinatorError.duplicateChild
        }
        if let existingParent = coordinator.parent, existingParent !== self {
            throw CoordinatorError.alreadyParented
        }

        if let base = coordinator as? BaseCoordinatorParentLinkable {
            base.setParent(self)
        }
        children.append(coordinator)
    }

    /// Releases a specific child coordinator. Idempotent.
    public func removeChild(_ coordinator: AnyCoordinator) {
        children.removeAll { $0 === coordinator }
        if let base = coordinator as? BaseCoordinatorParentLinkable {
            base.setParent(nil)
        }
    }
}

// MARK: - Internal cascading helpers

/// Internal protocol used by `finish(_:)` to recurse into grandchildren
/// without a generic-over-Result constraint.
protocol BaseCoordinatorCleanable: AnyCoordinator {
    func cleanForParentFinish()
    func detachChild(_ child: AnyCoordinator)
}

/// Internal protocol for parent-pointer wiring.
protocol BaseCoordinatorParentLinkable: AnyCoordinator {
    func setParent(_ parent: AnyCoordinator?)
}

extension BaseCoordinator: BaseCoordinatorCleanable, BaseCoordinatorParentLinkable {

    func cleanForParentFinish() {
        for child in children {
            if let baseChild = child as? BaseCoordinatorCleanable {
                baseChild.cleanForParentFinish()
            }
        }
        onFinish.send(completion: .finished)
        cancellables.removeAll()
        children.removeAll()
        parent = nil
    }

    func detachChild(_ child: AnyCoordinator) {
        children.removeAll { $0 === child }
    }

    func setParent(_ parent: AnyCoordinator?) {
        self.parent = parent
    }
}
