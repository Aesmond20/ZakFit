//
//  SessionStore.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

@Observable
final class SessionStore {
    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(User)
    }
    
    private(set) var state: State = .loading
    private let auth = AuthService()
    
    init() {
        // Token expiré ou refusé par l'API → retour à l'écran de connexion.
        APIClient.shared.onUnauthorized = { [weak self] in
            self?.signOut()
        }
    }
    
    var user: User? {
        if case .signedIn(let user) = state { user } else { nil }
    }
    
    /// Au lancement : un token dans le Keychain → on recharge le profil avec GET /users/me.
    func restore() async {
        guard auth.hasToken else {
            state = .signedOut
            return
        }
        do {
            state = .signedIn(try await auth.currentUser())
        } catch {
            state = .signedOut
        }
    }
    
    func didAuthenticate(_ user: User) {
        state = .signedIn(user)
    }
    
    func update(_ user: User) {
        state = .signedIn(user)
    }
    
    func signOut() {
        auth.logout()
        state = .signedOut
    }
}
