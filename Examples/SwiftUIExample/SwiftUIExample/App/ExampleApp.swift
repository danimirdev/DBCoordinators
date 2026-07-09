//
//  ExampleApp.swift
//  SwiftUIExample
//
//  A pure SwiftUI app driven by DBCoordinators: a tab container coordinator
//  whose tabs each render through a `NavigationHost`. See `SwiftUIDemoView`.
//

import SwiftUI

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            SwiftUIDemoView()
        }
    }
}
