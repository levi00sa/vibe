import SwiftUI

struct EmailSignup: View {
    @EnvironmentObject var auth: AuthManager
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage = ""
    @State private var showError: Bool = false
    @State private var gotoNextScreen: Bool = false
    
    var body: some View {
        ZStack {
            Color("F9F7F2").ignoresSafeArea()
        
            VStack(spacing: 24) {
                Spacer()
                VStack(alignment: .leading, spacing: -4) {
                    Text("Create an")
                        .font(Font.custom("halfre", size: 48).weight(.bold))
                        .foregroundStyle(.black)
                    Text("account.")
                        .font(Font.custom("halfre", size: 48).weight(.bold))
                        .foregroundStyle(.black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                Spacer()
                // Email field
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .padding()
                    .background(Capsule().stroke(Color.black, lineWidth: 1))
                    .padding(.horizontal, 24)

                // Password field
                SecureField("Password", text: $password)
                    .padding()
                    .background(Capsule().stroke(Color.black, lineWidth: 1))
                    .padding(.horizontal, 24)
                
                // Sign up button
                Button(action: { Task { await signUp() } }) {
                    if isLoading {
                        ProgressView().tint(.white).frame(maxWidth: .infinity)
                    } else {
                        Text("Sign up")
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
                .disabled(isLoading || email.isEmpty || password.isEmpty)
                                    
                VStack(spacing: 12) {
                    ContinueButton(title: "Continue with Apple", systemImage: "apple.logo") { }
                    ContinueButton(title: "Continue with Facebook", systemImage: "f.circle.fill") { }
                    ContinueButton(title: "Continue with Google", systemImage: "globe") { } // safer SF Symbol
                }
                Spacer()
                
                NavigationLink(destination: LoginScreen()) {
                    Text("Already have an account? Log in")
                        .font(Font.custom("halfre", size: 16))
                        .foregroundColor(.black)
                }
                .padding(.bottom, 24)
            }
        }
        .navigationDestination(isPresented: $gotoNextScreen){
            MapScreen()
        }
        
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    
    private func signUp() async {
        isLoading = true
        do {
            try await auth.signUp(email: email, password: password)
            gotoNextScreen = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        isLoading = false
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
            .frame(width: 320, height: 20)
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
    EmailSignup()
        .environmentObject(AuthManager())
}


