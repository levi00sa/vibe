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
                    
                    VStack(alignment: .leading, spacing: -4) {
                        Text("Welcome.")
                            .font(Font.custom("halfre", size: 48).weight(.bold))
                            .foregroundStyle(.black)
                        Text("Let's get to it.")
                            .font(Font.custom("halfre", size: 48).weight(.bold))
                            .foregroundStyle(.black)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    
                    // Logo / illustration
                    Image("loginscreen").resizable().scaledToFit().frame(height: 300)
                    
                    VStack(spacing: 12) {
                        ContinueButton(title: "Continue with email address", systemImage: "envelope.fill") {
                            // Navigate to email flow
                            gotoEmailSignup = true
                        }
                        .navigationDestination(isPresented: $gotoEmailSignup) {
                            EmailSignup()
                        }
                        
                        ContinueButton(title: "Continue with Apple", systemImage: "apple.logo") {
                            // Trigger Sign in with Apple
                        }
                        
                        ContinueButton(title: "Continue with Facebook", systemImage: "f.circle.fill") {
                            // Trigger Facebook sign-in
                        }
                        
                        ContinueButton(title: "Continue with Google", systemImage: "g.circle.fill") {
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

private struct ContinueButton: View {
    let title: String
    let systemImage: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(Font.custom("halfre", size: 18))
                Spacer()
            }
            .foregroundStyle(.black)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(Color.black.opacity(0.85), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .disabled(false)
        .opacity(1.0)
    }
}

#Preview {
    CreateAccount()
}
