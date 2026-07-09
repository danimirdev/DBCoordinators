//
//  MockNavigationContext.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Coordinators

final class MockNavigationContext: NavigationContext {
    private(set) var pushCallCount = 0
    private(set) var pushScreens: [AnyObject] = []
    private(set) var pushAnimatedFlags: [Bool] = []
    private(set) var popCallCount = 0
    private(set) var popAnimatedFlags: [Bool] = []
    private(set) var popToRootCallCount = 0
    private(set) var popToRootAnimatedFlags: [Bool] = []
    private(set) var presentCallCount = 0
    private(set) var presentScreens: [AnyObject] = []
    private(set) var presentAnimatedFlags: [Bool] = []
    private(set) var dismissCallCount = 0
    private(set) var dismissAnimatedFlags: [Bool] = []
    private(set) var dismissCompletions: [(() -> Void)?] = []
    private(set) var replacePathCallCount = 0
    private(set) var replacePathScreens: [[AnyObject]] = []
    private(set) var replacePathAnimatedFlags: [Bool] = []

    var presentedChild: AnyObject?

    func push(_ screen: AnyObject, animated: Bool) {
        pushCallCount += 1
        pushScreens.append(screen)
        pushAnimatedFlags.append(animated)
    }

    func pop(animated: Bool) {
        popCallCount += 1
        popAnimatedFlags.append(animated)
    }

    func popToRoot(animated: Bool) {
        popToRootCallCount += 1
        popToRootAnimatedFlags.append(animated)
    }

    func present(_ screen: AnyObject, animated: Bool) {
        presentCallCount += 1
        presentScreens.append(screen)
        presentAnimatedFlags.append(animated)
        presentedChild = screen
    }

    func dismiss(animated: Bool, completion: (() -> Void)?) {
        dismissCallCount += 1
        dismissAnimatedFlags.append(animated)
        dismissCompletions.append(completion)
        presentedChild = nil
        completion?()
    }

    func replacePath(_ screens: [AnyObject], animated: Bool) {
        replacePathCallCount += 1
        replacePathScreens.append(screens)
        replacePathAnimatedFlags.append(animated)
    }
}
