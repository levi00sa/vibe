//
//  ContentView.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/17/26.
//

import SwiftUI
import SwiftData

struct VibeLandingPage: View {
    // Controls whether we show the splash screen after a brief delay
    @State private var showSplash = false

    var body: some View {
        Group {
            if showSplash {
                SplashScreen()
            } else {
                ZStack {
                    Color("FFFCF2").ignoresSafeArea()
                    VStack(spacing: 20){
                        Image("developer_logo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 50)
                            .padding(.top, 60)
                        Spacer()
                        VStack(spacing: 20){
                            Image("vibe_logo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 300)
                            Text("Find your crowd, anywhere.")
                                .font(.system(size: 14)).italic(true)
                                .padding(.top, -100)
                        }

                        ZStack(alignment: .bottom) {
                            Image("splashscreen")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 400, height: 400)
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    showSplash = true
                }
            }
        }
    }
}

#Preview {
    VibeLandingPage()
        .environmentObject(AuthManager())
        .modelContainer(for: Item.self, inMemory: true)
}
