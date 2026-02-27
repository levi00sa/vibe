# vibe

`vibe` is an iOS app built with SwiftUI.  
It currently includes onboarding/auth screens, Supabase auth integration, and an in-progress map experience.

## Tech Stack

- SwiftUI
- MapKit
- CoreLocation
- Supabase (`supabase-swift`)

## Project Structure

- `vibe/App` - app entry point
- `vibe/Core/Supabase` - auth and Supabase client
- `vibe/Features/Onboarding` - splash, create account, login, signup flows
- `vibe/Features/Map` - map screen and location handling
- `vibe/Resources/Assets.xcassets` - images/colors
- `vibe/Shared/Theme/Fonts` - custom fonts

## Getting Started

1. Open `vibe.xcodeproj` in Xcode.
2. Ensure Swift Package dependencies resolve (`supabase-swift`).
3. Configure Supabase keys/URL in your Supabase client config.
4. In `Info.plist`, ensure location usage description is set:
   - `Privacy - Location When In Use Usage Description`
5. Build and run the `vibe` scheme on a simulator or device.

## Current Features

- Email signup/login UI flow
- Navigation from onboarding to auth screens
- Basic map screen scaffold
- Location permission request and user-position centering
- Empty-state sections for nearby content and nearby friends

## Notes

- The map "drop pin / shout" popup is intended as an in-map overlay (not a separate screen).
- Nearby cards/friends are currently wired as empty-first state and are ready for backend data integration.

