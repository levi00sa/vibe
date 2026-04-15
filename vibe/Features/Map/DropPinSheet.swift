//
//  DropPinSheet.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/27/26.
//

import SwiftUI
import PhotosUI
import MapKit

struct DropPinSheet: View {
    private enum Audience: String, CaseIterable {
        case `public` = "Public"
        case friends = "Friends"
        case `private` = "Private"
    }

    private struct PreviewPin: Identifiable {
        let id = UUID()
        let coordinate: CLLocationCoordinate2D
    }

    @ObservedObject var vm: MapScreenViewModel
    @Binding var selectedPhotoItem: PhotosPickerItem?
    var onCancel: () -> Void

    @State private var audience: Audience = .public

    var body: some View {
        VStack(spacing: 14) {
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: 110, height: 9)
                .padding(.top, 2)

            header
            addPhotoCard
            locationCard
            textCard
            audienceCard
            actionButtons
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.34, green: 0.53, blue: 1.00),
                            Color(red: 0.29, green: 0.45, blue: 0.96)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.25), radius: 20, y: 10)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

private extension DropPinSheet {
    var header: some View {
        HStack(alignment: .center) {
            Text("DROP A PIN!")
                .font(.custom("Airone", size: 30))
                .foregroundColor(.white)

            Spacer(minLength: 12)

            Button {
                vm.handleMapTap(vm.region.center)
                Task { await vm.pinSelectedLocation() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "location.fill")
                    Text("Use Current Location")
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
            }
        }
    }

    var addPhotoCard: some View {
        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
            VStack(spacing: 4) {
                HStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                    Text(vm.selectedPhotoData == nil ? "Add Photo" : "Photo Added")
                }
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

                Text("(or drag & drop)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.65))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.26), Color.white.opacity(0.18)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    var locationCard: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "mappin")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.red.opacity(0.75))

                Text(locationTitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.28, green: 0.33, blue: 0.50))
                    .lineLimit(1)

                Spacer()

                Button("Change >") {
                    vm.pinnedLocationName = ""
                    vm.confirmedPinCoordinate = nil
                }
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Color(red: 0.55, green: 0.62, blue: 0.80))
            }

            Map(
                coordinateRegion: .constant(
                    MKCoordinateRegion(
                        center: activeCoordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                    )
                ),
                interactionModes: [],
                showsUserLocation: false,
                annotationItems: [PreviewPin(coordinate: activeCoordinate)]
            ) { item in
                MapMarker(coordinate: item.coordinate, tint: .red)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.92))
        )
    }

    var textCard: some View {
        VStack(spacing: 8) {
            TextField("What's the vibe?", text: $vm.newEventTitle)
                .font(.system(size: 24, weight: .regular))
                .foregroundColor(Color(red: 0.47, green: 0.51, blue: 0.66))

            Divider()
                .overlay(Color(red: 0.80, green: 0.82, blue: 0.88))

            TextField("Description", text: $vm.newEventSubtitle)
                .font(.system(size: 24, weight: .regular))
                .foregroundColor(Color(red: 0.47, green: 0.51, blue: 0.66))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.92))
        )
    }

    var audienceCard: some View {
        HStack(spacing: 0) {
            audienceButton(.public, icon: "globe")
            divider
            audienceButton(.friends, icon: "person.2.fill")
            divider
            audienceButton(.private, icon: "lock.fill")
        }
        .padding(8)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.35), Color.white.opacity(0.2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
    }

    var actionButtons: some View {
        HStack(spacing: 0) {
            Button("Cancel") {
                onCancel()
            }
            .font(.system(size: 24, weight: .medium))
            .foregroundColor(Color(red: 0.48, green: 0.55, blue: 0.75))
            .frame(maxWidth: .infinity)
            .frame(height: 64)

            Button {
                Task { await vm.saveEvent() }
            } label: {
                Text("Shout 🚀")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.30, green: 0.55, blue: 1.0), Color(red: 0.67, green: 0.32, blue: 0.95)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
            }
            .buttonStyle(.plain)
        }
        .background(
            Capsule()
                .fill(Color.white.opacity(0.86))
        )
    }

    var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.25))
            .frame(width: 1, height: 28)
    }

    var activeCoordinate: CLLocationCoordinate2D {
        vm.confirmedPinCoordinate ?? vm.previewPinCoordinate ?? vm.region.center
    }

    var locationTitle: String {
        if !vm.pinnedLocationName.isEmpty {
            return vm.pinnedLocationName
        }
        return "Tap map or use current location"
    }

    private func audienceButton(_ value: Audience, icon: String) -> some View {
        Button {
            audience = value
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(value.rawValue)
            }
            .font(.system(size: 17, weight: audience == value ? .bold : .medium))
            .foregroundColor(audience == value ? .white : Color(red: 0.32, green: 0.40, blue: 0.65))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                Group {
                    if audience == value {
                        Capsule()
                            .fill(Color.white.opacity(0.22))
                    } else {
                        Color.clear
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}
