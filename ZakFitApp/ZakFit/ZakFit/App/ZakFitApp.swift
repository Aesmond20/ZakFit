//
//  ZakFitApp.swift
//  ZakFit
//
//  Created by Aesmond on 02/12/2026.
//

import SwiftUI

@main
struct ZakFitApp: App {
    @State private var session = SessionStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(session)
                .task { await session.restore() }
        }
    }
}
