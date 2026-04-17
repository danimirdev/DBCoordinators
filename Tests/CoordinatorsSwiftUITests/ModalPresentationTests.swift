//
//  ModalPresentationTests.swift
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
final class ModalPresentationTests: XCTestCase {

    private func makeContext() -> (NavigationState, SwiftUINavigationContext) {
        let state = NavigationState(root: Dest.root)
        let context = SwiftUINavigationContext(state: state, registry: DestinationRegistry())
        return (state, context)
    }

    // T018
    func testFirstPresentSucceeds() {
        let (state, ctx) = makeContext()
        let request = ModalRequest(style: .sheet, content: { AnyView(Text("Hi")) })

        let result = ctx.present(request)

        if case .failure = result { XCTFail("Expected success") }
        XCTAssertNotNil(state.activeModal)
        XCTAssertEqual(state.activeModal?.id, request.id)
    }

    func testSecondPresentIsRejected() {
        let (state, ctx) = makeContext()
        let first = ModalRequest(style: .sheet, content: { AnyView(Text("A")) })
        let second = ModalRequest(style: .sheet, content: { AnyView(Text("B")) })

        _ = ctx.present(first)
        let result = ctx.present(second)

        switch result {
        case .success:
            XCTFail("Second present must be rejected")
        case .failure(let error):
            XCTAssertEqual(error, .alreadyPresented)
        }
        XCTAssertEqual(state.activeModal?.id, first.id, "Active modal must not change on reject")
    }

    func testDismissModalClearsStateAndFiresCallback() {
        let (state, ctx) = makeContext()
        var dismissed = false
        let request = ModalRequest(
            style: .sheet,
            content: { AnyView(Text("Hi")) },
            onDismiss: { dismissed = true }
        )
        _ = ctx.present(request)

        ctx.dismissModal()

        XCTAssertNil(state.activeModal)
        XCTAssertTrue(dismissed)
    }

    func testDismissModalWhenNoModalIsNoOp() {
        let (state, ctx) = makeContext()

        ctx.dismissModal()

        XCTAssertNil(state.activeModal)
    }

    func testPresentAfterDismissSucceeds() {
        let (_, ctx) = makeContext()
        let first = ModalRequest(style: .sheet, content: { AnyView(Text("A")) })
        let second = ModalRequest(style: .sheet, content: { AnyView(Text("B")) })

        _ = ctx.present(first)
        ctx.dismissModal()
        let result = ctx.present(second)

        if case .failure = result { XCTFail("Expected success after dismiss") }
    }
}
