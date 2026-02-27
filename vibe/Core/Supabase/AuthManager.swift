//
//  AuthManager.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/21/26.
//

import SwiftUI
import Combine
import Supabase

@MainActor

class AuthManager: ObservableObject {
    @Published var isLoggedIn = false
    @Published var user: User?
    
    private func isValid(_ session: Session?) -> Bool {
        guard let session else { return false }
        // New behavior note: if you opt-in to emitting the local session as the initial session,
        // make sure to ignore expired sessions here so users aren't considered logged in.
        return !session.isExpired
    }
    
    init() {
        Task{
            for await state in supabase.auth.authStateChanges{
                let session = state.session
                if isValid(session) {
                    isLoggedIn = true
                    user = session?.user
                } else {
                    isLoggedIn = false
                    user = nil
                }
            }
        }
    }
    // Signup
    func signUp(email: String, password: String) async throws {
        try await supabase.auth.signUp(email: email, password: password)
    }
    
    // Login
    func signIn(email: String, password: String) async throws {
        try await supabase.auth.signIn(email: email, password: password)
    }

    func signOut() async throws {
        try await supabase.auth.signOut()
    }
}

    
    

