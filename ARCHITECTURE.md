# DBCoordinators — Architecture

This document records the key design decisions behind DBCoordinators so that new contributors can reason about edge cases without reverse-engineering the code. For API reference, read the `///` doc comments in each source file — this document is intentionally about *why*, not *what*.

## Goals

1. **Platform-agnostic coordinator hierarchy.** The core library must not import UIKit or SwiftUI, so any flow can be tested without spinning up a view layer.
2. **Typed results with heterogeneous storage.** A parent must be able to hold children whose `Result` types differ.
3. **Zero third-party dependencies.** The library depends only on Foundation, Combine, and the platform adapter (UIKit or SwiftUI).

## The five decisions

### 1. `AnyCoordinator` (no-PAT) + `Coordinator<Result>` (PAT)

Two protocols exist on purpose:

- [`AnyCoordinator`](Sources/Coordinators/AnyCoordinator.swift) has **no `associatedtype`**. It carries the parent/children edges, the navigation context, the presentation identity, and the Combine subscription bag. Because it is not a PAT protocol, it can be stored in heterogeneous collections: `children: [AnyCoordinator]`.
- [`Coordinator`](Sources/Coordinators/Coordinator.swift) refines `AnyCoordinator` and adds `associatedtype Result` plus `onFinish: PassthroughSubject<Result, Never>`. Concrete flows subclass `BaseCoordinator<Result>`.

Without this split you cannot have `[Coordinator<LoginResult>, Coordinator<Void>]` in the same array. With it, hierarchy traversal uses `AnyCoordinator`, but each node still emits a strongly-typed `Result` to its parent.

### 2. `NavigationContext` uses `AnyObject` for screens

[`NavigationContext`](Sources/Coordinators/NavigationContext.swift) defines `push(_ screen: AnyObject, ...)` rather than a generic `push<Screen>`. The deliberate cost: every platform adapter `as?`-casts inside its implementation. The deliberate benefit: the core protocol does not import UIKit, SwiftUI, or any view type. `UIKitNavigationContext` downcasts to `UIViewController`; a hypothetical macOS adapter would downcast to `NSViewController`.

### 3. `SwiftUINavigationContext` does **not** conform to `NavigationContext`

SwiftUI views are value types, so the `push(_ screen: AnyObject, ...)` contract is a poor fit — you would have to box views in a reference type and then cast them back. Instead, `SwiftUINavigationContext` exposes a typed destination API (`push<D: NavigationDestination>(_:)`) driven by a [`DestinationRegistry`](Sources/CoordinatorsSwiftUI/DestinationRegistry.swift).

The coordinator-side code (event sinks, `BaseCoordinator.finish`, child composition) stays identical across both adapters — only the presentation-layer API differs.

### 4. `findTop()` resolution order: modal → tab → last-child

[`CoordinatorTopSearch`](Sources/Coordinators/CoordinatorTopSearch.swift) answers the question "which coordinator is visually on top right now?" for deep-link routing and cross-cutting concerns. Resolution:

1. **Modal precedence.** If `navigationContext.presentedChild` matches any child's `presentationIdentity`, recurse into that child. This is why `AnyCoordinator` exposes `presentationIdentity: AnyObject?` — it lets `findTop()` cross modal boundaries without knowing anything about UIKit presentation APIs.
2. **Tab-aware.** If the current node conforms to `TabContainerCoordinator`, recurse into the selected tab rather than the last-added child.
3. **Last-added child.** Default fallback.

The traversal keeps a `Set<ObjectIdentifier>` of visited nodes so malformed hierarchies (parent/child cycles) terminate instead of stack-overflowing.

### 5. Lifecycle: `start()` → `addChild()` → `finish()` with cascade cleanup

[`BaseCoordinator.finish(_:dismiss:animated:completion:)`](Sources/Coordinators/BaseCoordinator.swift):

1. Recursively tells every descendant to clean itself (via the internal `BaseCoordinatorInternal` protocol that erases `<Result>`).
2. Emits the typed result on `onFinish` and completes the subject.
3. Clears the coordinator's own `cancellables`, `children`, and `parent` reference.
4. Asks the parent to detach this coordinator.
5. Optionally dismisses the `navigationContext` (opt-out for tab children, which would disappear with their tab if dismissed).

The `parent` edge is `weak` by contract (see the doc on [`AnyCoordinator.parent`](Sources/Coordinators/AnyCoordinator.swift)) so the tree does not retain cycles. Retention flows one way: parent → children.

## When each decision pays off

- **Testing.** Because `NavigationContext` is a protocol, the Core test target exercises the entire coordinator hierarchy with a `MockNavigationContext` — no UIKit, no SwiftUI, no simulator required.
- **Porting.** Adding a new platform adapter (macOS AppKit, watchOS, …) only requires a new `NavigationContext` implementation. Every coordinator written against Core works unchanged.
- **Deep links.** `findTop()` lets a deep-link handler say "deliver this to whoever is on top" without walking the tree manually.
- **Memory safety.** The contract of weak `parent` + strong `children` + cascade cleanup is covered by [`BaseCoordinatorChildTests.testNoRetainCycleBetweenParentAndChild`](Tests/CoordinatorsTests/BaseCoordinatorChildTests.swift) and its UIKit/SwiftUI counterparts. When in doubt, add a `weak var weakX` assertion to a new test.
