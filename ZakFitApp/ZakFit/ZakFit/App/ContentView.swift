//
//  ContentView.swift
//  ZakFit
//
//  Created by Aesmond on 02/12/2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(SessionStore.self) private var session
    
    var body: some View {
        Group {
            switch session.state {
            case .loading:
                ProgressView()
                    .tint(Color(.brand))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .screenBackground()
            case .signedOut:
                LoginView()
            case .signedIn(let user):
                if user.isProfileComplete {
                MainTabView()
                } else {
                    ProfileCompletionView(user: user)
                }
            }
        }
        .animation(.default, value: session.state)
    }
}

#Preview {
    ContentView()
        .environment(SessionStore())
}
