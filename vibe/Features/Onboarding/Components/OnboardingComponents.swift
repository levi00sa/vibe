import SwiftUI

struct OnboardingTitle: View {
    let lineOne: String
    let lineTwo: String

    var body: some View {
        VStack(alignment: .leading, spacing: -4) {
            Text(lineOne)
                .font(Font.custom("halfre", size: 48).weight(.bold))
                .foregroundStyle(.black)
            Text(lineTwo)
                .font(Font.custom("halfre", size: 48).weight(.bold))
                .foregroundStyle(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
    }
}

struct AuthContinueButton: View {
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
    }
}
