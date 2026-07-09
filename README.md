# DBCoordinators

Coordinator pattern for SwiftUI + UIKit iOS apps. Three targets:

- `Coordinators` — platform-agnostic core (`AnyCoordinator`, `Coordinator`, `BaseCoordinator`, `NavigationContext`, `TabContainerCoordinator`, `ScreenModule`, `ScreenViewModel`, `CoordinatorError`, `findTop()`, navigation helpers).
- `CoordinatorsUIKit` — `UIKitNavigationContext`, `UIKitTabBarCoordinator`, `UIViewController+NavigationBarConfiguration`.
- `CoordinatorsSwiftUI` — `NavigationHost`, `NavigationState`, `SwiftUINavigationContext`, `SwiftUITabContainerCoordinator`, typed-destination APIs.

Requires Swift 5.9+, iOS 17+, macOS 14+. No third-party dependencies.

## Migrating from an earlier version

The 011-dbcoordinators-advanced-patterns milestone introduced the following breaking change:

- **`BaseCoordinator.addChild(_:)` now `throws`**. It rejects duplicate-add and re-parenting with `CoordinatorError.duplicateChild` / `.alreadyParented`. Migration:

  Before:

  ```swift
  parent.addChild(child)
  ```

  After:

  ```swift
  try? parent.addChild(child)          // opt-out of error handling
  // or
  try parent.addChild(child)           // propagate setup errors
  ```

No other existing public surface is breaking. New additions (`AnyCoordinator`, `findTop()`, navigation helpers, `CoordinatorError`, `TabContainerCoordinator`, tab drivers, `finish` auto-dismiss, `NavigationContext.presentedChild`) are source-compatible — consumers can adopt incrementally.

## Example app

See [`Examples/`](Examples/) for two runnable iOS apps — one SwiftUI, one UIKit —
that exercise the coordinator core (list → detail, modal, tabs, deep link).
Generate a project with `cd Examples/SwiftUIExample && xcodegen generate` (or
`Examples/UIKitExample`).
