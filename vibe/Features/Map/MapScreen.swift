//
//  MapScreen.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/21/26.
//

import SwiftUI
import MapKit
import CoreLocation
import Combine

struct MapScreen: View {
    @StateObject private var locationManager = MapLocationManager()
    @State private var searchText = ""
    @State private var nearbyItems: [NearbyItem] = []
    @State private var nearbyFriends: [FriendItem] = []

    var body: some View {
        ZStack {
            Map(coordinateRegion: $locationManager.region, showsUserLocation: true)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                Spacer()

                floatingCards

                bottomSheet
            }
        }
        .onAppear { locationManager.requestLocation() }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.black.opacity(0.75))
                TextField("search for events", text: $searchText)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(
                Capsule().fill(Color.white.opacity(0.75))
            )

            Button {} label: {
                Image(systemName: "location.north.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.black.opacity(0.8))
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Color.white.opacity(0.75)))
            }
        }
    }

    private var floatingCards: some View {
        VStack(alignment: .trailing, spacing: 14) {
            ForEach(Array(nearbyItems.prefix(2).enumerated()), id: \.element.id) { _, item in
                floatingCard(text: item.title.uppercased())
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
        .opacity(nearbyItems.isEmpty ? 0 : 1)
    }

    private var bottomSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("what’s nearby you?")
                .font(.custom("NeulisCursive-SemiBold", size: 25))

            if nearbyItems.isEmpty {
                emptySectionCard(message: "No nearby events yet.")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(nearbyItems) { item in
                            nearbyCard(title: item.title, subtitle: item.subtitle)
                        }
                    }
                }
            }

            Text("friends nearby")
                .font(.custom("NeulisCursive-SemiBold", size: 25))

            if nearbyFriends.isEmpty {
                emptySectionCard(message: "No friends nearby right now.")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(nearbyFriends) { friend in
                            VStack(spacing: 6) {
                                Circle()
                                    .fill(Color.blue.opacity(0.2))
                                    .frame(width: 58, height: 58)
                                Text(friend.handle)
                                    .font(.caption2)
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.92))
        )
        .padding(.horizontal, 10)
        .padding(.bottom, 6)
    }

    private func floatingCard(text: String) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .black, design: .rounded))
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.86))
            )
    }

    private func nearbyCard(title: String, subtitle: String) -> some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 255, height: 150)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(12)
        }
    }

    private func emptySectionCard(message: String) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.black.opacity(0.06))
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .overlay(
                Text(message)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.black.opacity(0.6))
            )
    }
}

private struct NearbyItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
}

private struct FriendItem: Identifiable {
    let id = UUID()
    let handle: String
}

final class MapLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 14.5995, longitude: 120.9842),
        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestLocation() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        region.center = loc.coordinate
    }
}


#Preview {
    NavigationStack {
        MapScreen()
    }
}
