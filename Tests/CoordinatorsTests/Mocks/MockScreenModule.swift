//
//  MockScreenModule.swift
//  CoordinatorsTests
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Combine
import Foundation
import Coordinators

final class MockScreenModule<Event>: ScreenModule {
    let screen: AnyObject
    let onEventSubject = PassthroughSubject<Event, Never>()

    init(screen: AnyObject = NSObject()) {
        self.screen = screen
    }
}
