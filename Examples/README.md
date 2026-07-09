# Examples

Two standalone iOS apps that adopt **DBCoordinators**, one per UI layer. Both
implement the same feature — a catalog list → detail, an "About" modal, two
tabs, and a deep link — so you can compare the layers side by side. In both, the
navigation logic lives in `BaseCoordinator` subclasses that react to
`ScreenModule` events over Combine; the screens hold no routing.

| Project | Layer | Highlights |
| --- | --- | --- |
| [`SwiftUIExample/`](SwiftUIExample) | SwiftUI | `NavigationHost`, typed `NavigationDestination`s + `DestinationRegistry`, `.sheet` modal via `ModalRequest`, deep link via `replacePath`, tabs via `SwiftUITabContainerCoordinator` |
| [`UIKitExample/`](UIKitExample) | UIKit | `UIKitNavigationContext` over `UINavigationController`, `UIKitTabBarCoordinator`, modal `present`, classic `AppDelegate` window |

## Running an example

Each `.xcodeproj` is **generated** from its `project.yml` with
[XcodeGen](https://github.com/yonaskolb/XcodeGen) (so it isn't checked in). Each
references the package two directories up as a local Swift package.

```sh
brew install xcodegen                 # once, if you don't have it

cd Examples/SwiftUIExample            # or Examples/UIKitExample
xcodegen generate                     # creates <Name>.xcodeproj
open SwiftUIExample.xcodeproj         # or UIKitExample.xcodeproj
```

Then run the matching scheme on an iOS 17+ simulator. Or from the command line:

```sh
xcodebuild -project SwiftUIExample.xcodeproj \
  -scheme SwiftUIExample \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

## Where to look

| Concept | SwiftUI | UIKit |
| --- | --- | --- |
| Coordinator + event routing | [`CatalogCoordinator.swift`](SwiftUIExample/SwiftUIExample/CatalogCoordinator.swift) | [`CatalogCoordinatorUIKit.swift`](UIKitExample/UIKitExample/CatalogCoordinatorUIKit.swift) |
| Screen emitting events | [`CatalogModules.swift`](SwiftUIExample/SwiftUIExample/CatalogModules.swift) | [`ItemListViewController.swift`](UIKitExample/UIKitExample/ItemListViewController.swift) |
| Tabs + coordinator retention | [`SwiftUIDemoView.swift`](SwiftUIExample/SwiftUIExample/SwiftUIDemoView.swift) | [`AppCoordinator.swift`](UIKitExample/UIKitExample/AppCoordinator.swift) |

> **Retention rule:** a coordinator must stay alive while its UI is on screen.
> SwiftUI keeps them in an `@Observable` model held by `@State`; UIKit keeps them
> in the `AppDelegate`. Losing that reference is the most common adoption bug.
