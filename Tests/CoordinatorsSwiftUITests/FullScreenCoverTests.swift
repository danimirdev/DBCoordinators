//
//  FullScreenCoverTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
import SwiftUI
@testable import CoordinatorsSwiftUI

private enum Dest: NavigationDestination {
    case root
}

@MainActor
final class FullScreenCoverTests: XCTestCase {

    // T019
    func testFullScreenCoverStoresStyle() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let request = ModalRequest(style: .fullScreenCover, content: { AnyView(Text("FS")) })

        _ = ctx.present(request)

        XCTAssertEqual(state.activeModal?.style, .fullScreenCover)
    }

    func testRejectRuleAppliesAcrossStyles() {
        let state = NavigationState(root: Dest.root)
        let ctx = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        let firstSheet = ModalRequest(style: .sheet, content: { AnyView(Text("A")) })
        let secondFullScreen = ModalRequest(style: .fullScreenCover, content: { AnyView(Text("B")) })

        _ = ctx.present(firstSheet)
        let result = ctx.present(secondFullScreen)

        switch result {
        case .success:
            XCTFail("Reject rule must apply regardless of style")
        case .failure(let error):
            XCTAssertEqual(error, .alreadyPresented)
        }
        XCTAssertEqual(state.activeModal?.style, .sheet)
    }
}
