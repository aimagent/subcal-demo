//
//  SubCalDemoApp.swift
//  SubCalDemo
//

import SwiftUI

@main
struct SubCalDemoApp: App {
    var body: some Scene {
        WindowGroup {
            SubscriptionsView()
                .adaptiveSceneContainer()
                .preferredColorScheme(.light)
        }
    }
}
