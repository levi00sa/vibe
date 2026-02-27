//
//  CreateAccount.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/18/26.
//

import SwiftUI
import Foundation

struct CreateAccount: View {
    @EnvironmentObject var auth: AuthManager
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var gotoEmailSignup: Bool = false
    
    var body: some View {
        NavigationStack{
            ZStack {
                Color("F9F7F2").ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer(minLength: 24)
                    
                    OnboardingTitle(lineOne: "Welcome.", lineTwo: "Let's get to it.")
                    
                    // Logo / illustration
                    Image("loginscreen").resizable().scaledToFit().frame(height: 300)
                    
                    VStack(spacing: 12) {
                        AuthContinueButton(title: "Continue with email address", systemImage: "envelope.fill") {
                            // Navigate to email flow
                            gotoEmailSignup = true
                        }
                        .navigationDestination(isPresented: $gotoEmailSignup) {
                            EmailSignup()
                        }
                        
                        AuthContinueButton(title: "Continue with Apple", systemImage: "apple.logo") {
                            // Trigger Sign in with Apple
                        }
                        
                        AuthContinueButton(title: "Continue with Facebook", systemImage: "f.circle.fill") {
                            // Trigger Facebook sign-in
                        }
                        
                        AuthContinueButton(title: "Continue with Google", systemImage: "g.circle.fill") {
                            // Trigger Google sign-in
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(.top, 4)
                            .padding(.horizontal, 24)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Spacer(minLength: 24)
                }
            }
        }
    }
}

#Preview {
    CreateAccount()
        .environmentObject(AuthManager())
}
