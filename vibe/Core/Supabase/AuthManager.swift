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
    
    init() {
        Task{
            for await state in supabase.auth.authStateChanges{
                isLoggedIn = state.session != nil
                user = state.session?.user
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

    
    

