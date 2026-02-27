import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var auth: AuthManager

    var body: some View {
        Group {
            if auth.isLoggedIn {
                MapScreen()
            } else {
                VibeLandingPage()
            }
        }
    }
}

#Preview {
    AppRootView()
        .environmentObject(AuthManager())
}
