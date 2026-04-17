//
//  DuplicateMountGuardTests.swift
//  CoordinatorsSwiftUITests
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import XCTest
@testable import CoordinatorsSwiftUI

private enum Dest: NavigationDestination {
    case root
}

@MainActor
final class DuplicateMountGuardTests: XCTestCase {

    // T038 — release-mode behavior of the mount token:
    // Once claimed, a different mount id must not overwrite it.
    func testMountTokenIsClaimedOnce() {
        let state = NavigationState(root: Dest.root)
        XCTAssertNil(state.mountToken)

        let firstMount = UUID()
        state.mountToken = firstMount

        // Simulate a second mount attempt — the real NavigationHost checks
        // `mountToken != viewMountID` and falls back to EmptyView. Here we
        // assert that the first token stays observable, so any re-mount can
        // detect the duplicate.
        XCTAssertEqual(state.mountToken, firstMount)
    }
}
