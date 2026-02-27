//
//  LoginScreen.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/21/26.
//

import SwiftUI

struct LoginScreen: View {
    @EnvironmentObject var auth: AuthManager
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage = ""
    @State private var showError: Bool = false
    @State private var gotoMapScreen: Bool = false
    
    @State private var cooldownUntil: Date? = nil
    private var isInCooldown: Bool {
        if let until = cooldownUntil { return until > Date() }
        return false
    }
    
    var body: some View {
        ZStack {
            Color("F9F7F2").ignoresSafeArea()
        
            VStack(spacing: 24) {
                Spacer()
                OnboardingTitle(lineOne: "Welcome", lineTwo: "back!")
                Spacer()
                // Email field
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                #if os(iOS)
                    .textInputAutocapitalization(.never)
                #endif
                    .disableAutocorrection(true)
                    .padding()
                    .background(Capsule().stroke(Color.black, lineWidth: 1))
                    .padding(.horizontal, 24)

                // Password field
                SecureField("Password", text: $password)
                    .padding()
                    .background(Capsule().stroke(Color.black, lineWidth: 1))
                    .padding(.horizontal, 24)
                
                // Log in button
                Button(action: { Task { await login() } }) {
                    if isLoading {
                        ProgressView().tint(.white).frame(maxWidth: .infinity)
                    } else if isInCooldown, let until = cooldownUntil {
                        let remaining = Int(until.timeIntervalSinceNow.rounded())
                        Text("Try again in \(max(remaining, 1))s")
                            .font(Font.custom("halfre", size: 20))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Log in")
                            .font(Font.custom("halfre", size: 20))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(Color(red: 27/255, green: 163/255, blue: 121/255))
                )
                .padding(.horizontal, 24)
                .disabled(isLoading || email.isEmpty || password.isEmpty || isInCooldown)
                                    
                VStack(alignment: .leading, spacing: 12) {
                    AuthContinueButton(title: "Login with Apple", systemImage: "apple.logo") { }
                    AuthContinueButton(title: "Login with Facebook", systemImage: "f.circle.fill") { }
                    AuthContinueButton(title: "Login with Google", systemImage: "globe") { } // safer SF Symbol
                }
                .padding(.horizontal, 24)
                Spacer()
                
                NavigationLink(destination: EmailSignup()) {
                    Text("Need to create an account?")
                        .font(Font.custom("halfre", size: 16))
                        .foregroundColor(.black)
                }
                
                NavigationLink(destination: LoginScreen()) {
                    Text("Forgot Password?")
                        .font(Font.custom("halfre", size: 16))
                        .foregroundColor(.black)
                }
                .padding(.bottom, 24)
            }
        }
        .navigationDestination(isPresented: $gotoMapScreen) {
            MapScreen()
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    
    private func login() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await auth.signIn(email: email, password: password)
            cooldownUntil = nil
            gotoMapScreen = true
        } catch {
            let message = error.localizedDescription.lowercased()
            if message.contains("rate") || message.contains("too many") {
                errorMessage = "Too many requests for this email. Please wait a moment and try again."
                // Longer cooldown on rate limit errors
                cooldownUntil = Calendar.current.date(byAdding: .second, value: 30, to: Date())
            } else {
                errorMessage = error.localizedDescription
                cooldownUntil = nil
            }
            showError = true
        }
    }
}

#Preview {
    NavigationStack {
        LoginScreen()
            .environmentObject(AuthManager())
    }
}
