//
//  YoonclockApp.swift
//  Yoonclock
//

import SwiftUI

@main
struct YoonclockApp: App {
    @State private var store = ClockStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(nil) // faces carry their own palette
        }
    }
}
