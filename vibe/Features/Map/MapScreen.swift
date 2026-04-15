//
//  MapScreen.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/21/26.
//

import SwiftUI
import MapKit
import PhotosUI
#if canImport(UIKit)
import UIKit
#endif

struct MapScreen: View {
    private enum OverlayKind {
        case previewPin
        case confirmedPin
        case event(title: String)
    }

    private struct OverlayItem: Identifiable {
        let id = UUID()
        let coordinate: CLLocationCoordinate2D
        let kind: OverlayKind
    }

    @StateObject private var vm = MapScreenViewModel()
    @StateObject private var locationManager = MapLocationManager()
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var nearbyFriends: [FriendItem] = []

    var body: some View {
        ZStack {
            MapReader { proxy in
                Map(
                    coordinateRegion: $vm.region,
                    interactionModes: .all,
                    showsUserLocation: true,
                    annotationItems: overlayItems
                ) { item in
                    MapAnnotation(coordinate: item.coordinate) {
                        overlayView(for: item)
                    }
                }
                .ignoresSafeArea()
                .onTapGesture(coordinateSpace: .local) { screenPoint in
                    guard let coordinate = proxy.convert(screenPoint, from: .local) else { return }
                    vm.handleMapTap(coordinate)
                }
            }

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                Spacer()

                bottomSheet
            }

            if vm.isPresentingAddEvent {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            vm.closeAddEventSheet()
                        }
                    }

                DropPinSheet(
                    vm: vm,
                    selectedPhotoItem: $selectedPhotoItem,
                    onCancel: {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            vm.closeAddEventSheet()
                        }
                        vm.resetAddEventForm()
                        selectedPhotoItem = nil
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(1)
            }
        }
        .onAppear {
            locationManager.requestLocation()
            Task { await vm.loadPersistedEvents() }
        }
        .onReceive(locationManager.$region) { vm.region = $0 }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let newItem else {
                vm.selectedPhotoData = nil
                return
            }
            Task {
                vm.selectedPhotoData = try? await newItem.loadTransferable(type: Data.self)
            }
        }
        .alert("Error", isPresented: errorAlertBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(vm.errorMessage ?? "Unknown error")
        }
        .navigationBarBackButtonHidden(true)
    }

    private var overlayItems: [OverlayItem] {
        var items: [OverlayItem] = []
        if let preview = vm.previewPinCoordinate {
            items.append(OverlayItem(coordinate: preview, kind: .previewPin))
        }
        if let confirmed = vm.confirmedPinCoordinate {
            items.append(OverlayItem(coordinate: confirmed, kind: .confirmedPin))
        }
        items.append(
            contentsOf: vm.nearbyItems.compactMap { event in
                guard let coordinate = event.coordinate else { return nil }
                return OverlayItem(coordinate: coordinate, kind: .event(title: event.title))
            }
        )
        return items
    }

    @ViewBuilder
    private func overlayView(for item: OverlayItem) -> some View {
        switch item.kind {
        case .previewPin:
            Circle()
                .fill(Color.orange)
                .frame(width: 16, height: 16)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
        case .confirmedPin:
            Circle()
                .fill(Color.red)
                .frame(width: 16, height: 16)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
        case let .event(title):
            floatingCard(text: title)
        }
    }

    private var errorAlertBinding: Binding<Bool> {
        Binding(
            get: { vm.errorMessage != nil },
            set: { if !$0 { vm.errorMessage = nil } }
        )
    }

    private var addEventOverlay: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Drop a Pin!")
                    .font(.custom("Airone", size: 22))
                    .foregroundColor(.white)
                Spacer(minLength: 10)
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        vm.showDatePicker.toggle()
                    }
                } label: {
                    Image(systemName: vm.showDatePicker ? "calendar.badge.minus" : "calendar.badge.plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                }
            }

            VStack(spacing: 10) {
                TextField("What's the vibe?", text: $vm.newEventTitle)
                    .disableAutocorrection(true)
                    .padding(.horizontal, 12)
                    .frame(height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white)
                    )

                TextField("Description (optional)", text: $vm.newEventSubtitle)
                    .disableAutocorrection(true)
                    .padding(.horizontal, 12)
                    .frame(height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white)
                    )

                HStack(spacing: 10) {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                        HStack(spacing: 8) {
                            Image(systemName: "photo")
                            Text(vm.selectedPhotoData == nil ? "Add Photo" : "Photo Added")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.black)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .background(
                            Capsule().fill(Color.white)
                        )
                    }

                    Button {
                        Task { await vm.pinSelectedLocation() }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "mappin.and.ellipse")
                            Text(vm.confirmedPinCoordinate == nil ? "Pin Location" : "Pinned")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.black)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .background(
                            Capsule().fill(Color.white)
                        )
                    }
                    .disabled(vm.previewPinCoordinate == nil)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if vm.previewPinCoordinate == nil {
                    Text("Tap map to preview a location.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else if vm.confirmedPinCoordinate == nil {
                    Text("Press Pin Location to confirm.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if !vm.pinnedLocationName.isEmpty {
                    Text("Location: \(vm.pinnedLocationName)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if vm.showDatePicker {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("When?")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        HStack {
                            Text("From")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.white.opacity(0.85))
                                .frame(width: 40, alignment: .leading)
                            DatePicker(
                                "",
                                selection: $vm.eventStartDate,
                                in: Date()...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 44)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        }
                        HStack {
                            Text("To")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.white.opacity(0.85))
                                .frame(width: 40, alignment: .leading)
                            DatePicker(
                                "",
                                selection: $vm.eventEndDate,
                                in: Date()...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 44)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        }
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }

            HStack {
                Button("Cancel") {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        vm.closeAddEventSheet()
                    }
                    vm.resetAddEventForm()
                    selectedPhotoItem = nil
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black.opacity(0.7))
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(
                    Capsule()
                        .fill(Color.white)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.black.opacity(0.15), lineWidth: 1)
                )

                Spacer()

                Button {
                    Task {
                        await vm.saveEvent()
                        if !vm.isPresentingAddEvent {
                            selectedPhotoItem = nil
                        }
                    }
                } label: {
                    Text("Shout")
                        .font(.system(size: 16, weight: .bold))
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(
                            Capsule().fill(Color.black.opacity(0.9))
                        )
                        .foregroundStyle(Color.white)
                }
            }
            .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(red: 0.294, green: 0.471, blue: 0.965))
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .zIndex(1)
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.black.opacity(0.75))
                TextField("search map", text: $vm.searchText)
                    .disableAutocorrection(true)
                    .submitLabel(.search)
                    .onSubmit {
                        Task { await vm.searchLocation() }
                    }
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(
                Capsule().fill(Color.white.opacity(0.75))
            )

            Button {
                Task { await vm.searchLocation() }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.black.opacity(0.8))
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Color.white.opacity(0.75)))
            }
        }
    }

    private var bottomSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("what’s nearby you?")
                .font(.custom("NeulisCursive-SemiBold", size: 25))

            if vm.nearbyItems.isEmpty {
                emptySectionCard(message: "No nearby events yet.")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(vm.nearbyItems) { item in
                            nearbyCard(title: item.title, subtitle: item.subtitle, photoData: item.photoData)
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
        .overlay(alignment: .topTrailing) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    vm.openAddEventSheet()
                }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.black.opacity(0.85))
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                    )
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
            }
            .offset(x: -14, y: 4)
        }
        .padding(.horizontal, 10)
        .padding(.bottom, 6)
    }

    private func floatingCard(text: String) -> some View {
        Text(text)
            .font(.custom("Airone", size: 18))
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.86))
            )
    }

    private func nearbyCard(title: String, subtitle: String, photoData: Data?) -> some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 255, height: 150)
            //add tag for You, others who made the event
            #if canImport(UIKit)
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 255, height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            #endif

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Airone", size: 20))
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

#Preview {
    NavigationStack {
        MapScreen()
            .environmentObject(AuthManager())
    }
}
