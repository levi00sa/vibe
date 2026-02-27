//
//  SplashScreen.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/17/26.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct SplashScreen: View {
var body: some View {
        NavigationStack {
            ZStack {
                Color("F9F7F2").ignoresSafeArea()

                VibeMovingBackground()
                    .opacity(0.8)
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    Image("vibe_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 300)
                        .padding(.top, 24)
                    
                    VStack(alignment: .leading, spacing: -8) {
                        Text("meet us in")
                            .font(Font.custom("halfre", size: 28))
                            .foregroundStyle(.black)
                        
                        HStack(spacing: 4) {
                            Text("the")
                                .font(Font.custom("halfre", size: 28).weight(.bold))
                                .foregroundStyle(.black)
                            
                            Text("middle")
                                .font(Font.custom("Borel-Regular", size: 28).weight(.bold))
                                .foregroundStyle(.black)
                                .baselineOffset(-12)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    //TODO: create another stack
                    // Tags
                    TagWrap(tags: [
                        "coffee", "thrifting", "creative",
                        "walk", "sports", "games", "music",
                        "party", "movies", "books", "work"
                    ])
                    
                    .padding(.horizontal, 24)
                    Spacer()
                    
                    NavigationLink(destination: CreateAccount()){
                        Text("join the community")
                            .font(Font.custom("halfre", size: 25))
                            .foregroundColor(.white)
                            .padding(.vertical, 14)
                            //.frame(maxWidth: .infinity)
                            .background(Capsule().fill(Color.black))
                    }
                    .buttonStyle(VibeButtonStyle())
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

private struct CapsuleButton: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.black)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(Capsule().fill(Color.white))
            .overlay(
                Capsule()
                    .stroke(Color.black.opacity(0.8), lineWidth: 1)
            )
    }
}

struct TagWrap: View {
    let tags: [String]
    @State private var selectedTags: Set<String> = []
    
    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                let isSelected = selectedTags.contains(tag)
                
                Button(action: {
                    if isSelected {
                        selectedTags.remove(tag)
                    } else {
                        selectedTags.insert(tag)
                    }
                }) {
                    Text(tag)
                        .font(Font.custom("halfre", size: 28).weight(.medium))
                        .lineLimit(1)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.black : Color.clear)
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.black, lineWidth: 1)
                        )
                        .foregroundColor(isSelected ? .white : .black)
                        .animation(.easeInOut(duration: 0.15), value: isSelected)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 0
        var width: CGFloat = 0
        var height: CGFloat = 0
        
        var currentRowWidth: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if currentRowWidth + size.width > maxWidth {
                width = max(width, currentRowWidth)
                height += currentRowHeight + spacing
                currentRowWidth = size.width + spacing
                currentRowHeight = size.height
            } else {
                currentRowWidth += size.width + spacing
                currentRowHeight = max(currentRowHeight, size.height)
            }
        }
        
        height += currentRowHeight
        width = max(currentRowWidth, width)
        return CGSize(width: width, height: height)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            
            view.place(
                at: CGPoint(x: x, y: y),
                proposal: ProposedViewSize(size)
            )
            
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
struct VibeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, 15)
            .padding(.horizontal, 25)
            .background(Color.black)
            .foregroundColor(.white)
            .clipShape(Capsule())
            .cornerRadius(15)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

#if canImport(UIKit)
private extension View {
    func flattened() -> [AnyView] {
        // Best-effort flattening: wrap single view into array
        [AnyView(self)]
    }

    func sizeThatFits() -> CGSize {
        let controller = UIHostingController(rootView: self)
        let size = controller.sizeThatFits(in: CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
        return size
    }
}
#endif

struct VibeMovingBackground: View {
    @State private var isAnimating = false
    var body: some View {
        ZStack {
            Image("abstract")
                .resizable()
                .scaledToFill()
                .offset(y: isAnimating ? -15 : 15)
                .rotationEffect(.degrees(isAnimating ? 2 : -2))
                    .animation(.easeInOut(duration: 4.0)
                        .repeatForever(autoreverses: true),
                               value: isAnimating)
            }
            .onAppear(){
                isAnimating = true
        }
        
    }
}

#Preview {
    SplashScreen()
        .environmentObject(AuthManager())
}
