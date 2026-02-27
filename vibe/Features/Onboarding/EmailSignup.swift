import SwiftUI

struct EmailSignup: View {
    @EnvironmentObject var auth: AuthManager
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage = ""
    @State private var showError: Bool = false
    @State private var gotoNextScreen: Bool = false
    @State private var gotoLoginScreen: Bool = false
    
    var body: some View {
        NavigationStack {
            Color("F9F7F2").ignoresSafeArea()
        
            VStack(spacing: 24) {
                Spacer()
                OnboardingTitle(lineOne: "Create an", lineTwo: "account.")
                Spacer()
                // Email field
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                #if os(iOS)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                #endif
                .padding()
                .background(Capsule().stroke(Color.black, lineWidth: 1))
                .foregroundColor(isEmailValid ? .green : .red)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !email.isEmpty {
                    HStack {
                        Image(systemName: isEmailValid ? "checkmark.circle.fill":"xmark.circle.fill")
                        Text(isEmailValid ? "Valid email" : "Enter a valid email.").font(.caption)
                    }
                }
                // Password field
                SecureField("Password", text: $password)
                    .padding()
                    .background(Capsule().stroke(Color.black, lineWidth: 1))
                    .padding(.horizontal, 24)
                if !password.isEmpty {
                    HStack (spacing: 6){
                        ForEach(0..<3) {
                            index in RoundedRectangle(cornerRadius: 2)
                                .fill(barColor(for: index))
                                .frame(height: 4)
                        }
                    }
                    .padding(.horizontal, 32)
                    Text("Password strength: \(passwordStrength.label)")
                        .font(.caption)
                        .foregroundColor(passwordStrength.color)
                        .padding(.horizontal, 32)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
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
                .disabled(isLoading || !isEmailValid || passwordStrength == .weak)
                                    
                VStack(alignment: .leading, spacing: 12) {
                    AuthContinueButton(title: "Continue with Apple", systemImage: "apple.logo") { }
                    AuthContinueButton(title: "Continue with Facebook", systemImage: "f.circle.fill") { }
                    AuthContinueButton(title: "Continue with Google", systemImage: "globe") { } // safer SF Symbol
                }
                .padding(.horizontal, 24)
                Spacer()
                
                Button {
                    gotoLoginScreen = true
                } label: {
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
        .navigationDestination(isPresented: $gotoLoginScreen) {
            LoginScreen()
        }
        
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    private func barColor(for index: Int) -> Color {
        switch passwordStrength {
        case .weak:
            return index == 0 ? .red : Color.gray.opacity(0.3)
        case .medium:
            return index <= 1 ? .orange: Color.gray.opacity(0.3)
        case .strong:
            return passwordStrength.color
        }
    }
    
    @MainActor
    private func signUp() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await auth.signUp(email: email, password: password)
            try await auth.signIn(email: email, password: password)
            gotoNextScreen = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    private var isEmailValid: Bool {
        let emailRegex = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return email.range(of: emailRegex, options: .regularExpression) != nil && !email.isEmpty
    }
    private var passwordStrength: PasswordStrength {
        let length = password.count
        let hasUppercase = password.range(of:"[A-Z]", options: .regularExpression) != nil
        let hasLowercase = password.range(of:"[a-z]", options: .regularExpression) != nil
        let hasNumber = password.range(of:"[0-9]", options: .regularExpression) != nil
        let hasSpecial = password.range(of:"[^A-Za-z0-9]", options: .regularExpression) != nil
        let score = [length >= 8, hasUppercase, hasLowercase, hasNumber, hasSpecial].filter {$0} .count
        
        switch score {
        case 0...2: return .weak
        case 3...4: return .medium
        default: return .strong
        }
    }
    
    enum PasswordStrength {
        case weak, medium, strong
        
        var label: String {
            switch self {
            case .weak: return "Weak"
            case .medium: return "Medium"
            case .strong: return "Strong"
            }
        }
        
        var color: Color {
            switch self {
            case .weak: return .red
            case .medium: return .orange
            case .strong: return .green
            }
        }
    }
}

#Preview {
    NavigationStack {
        EmailSignup()
            .environmentObject(AuthManager())
    }
}
