//
//  MapScreenViewModel.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/27/26.
//

import Foundation
import MapKit
import CoreLocation
import PhotosUI
import Combine
import _PhotosUI_SwiftUI

@MainActor
final class MapScreenViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var searchResults: [MKMapItem] = []
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 14.5995, longitude: 120.9842),
        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )
    @Published var selectedPinCoordinate: CLLocationCoordinate2D? = nil
    @Published var pinnedLocationName: String = ""

    @Published var isPresentingAddEvent = false
    @Published var showDatePicker = false
    @Published var newEventTitle: String = ""
    @Published var newEventSubtitle: String = ""
    @Published var eventStartDate = Date()
    @Published var eventEndDate = Date().addingTimeInterval(3600)
    @Published var selectedPhotoData: Data? = nil

    @Published var nearbyItems: [NearbyItem] = []
    @Published var errorMessage: String? = nil

    private let eventManager = EventManager()

    func openAddEventSheet() {
        isPresentingAddEvent = true
    }

    func closeAddEventSheet() {
        isPresentingAddEvent = false
    }

    func handleMapTap(_ coordinate: CLLocationCoordinate2D) {
        selectedPinCoordinate = coordinate
        pinnedLocationName = ""
    }

    func loadPhotoData(from item: PhotosPickerItem?) async {
        guard let item else {
            selectedPhotoData = nil
            return
        }
        selectedPhotoData = try? await item.loadTransferable(type: Data.self)
    }

    func searchLocation() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = region

        do {
            let response = try await MKLocalSearch(request: request).start()
            searchResults = response.mapItems
            guard let item = response.mapItems.first else { return }

            let coordinate = item.placemark.coordinate
            region = MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
            )
            selectedPinCoordinate = coordinate
            pinnedLocationName = item.name
                ?? [item.placemark.locality, item.placemark.administrativeArea]
                    .compactMap { $0 }
                    .joined(separator: ", ")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func pinSelectedLocation() async {
        guard let coordinate = selectedPinCoordinate else { return }

        // Use CLGeocoder's async/await reverse geocoding
        let geocoder = CLGeocoder()
        do {
            let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let place = placemarks.first {
                let resolved = [place.name, place.locality, place.administrativeArea]
                    .compactMap { $0 }
                    .joined(separator: ", ")
                pinnedLocationName = resolved.isEmpty
                    ? String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
                    : resolved
            } else {
                pinnedLocationName = String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
            }
        } catch {
            pinnedLocationName = String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
        }
    }

    func saveEvent() async {
        let trimmedTitle = newEventTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        do {
            try await eventManager.saveEvent(
                title: trimmedTitle,
                description: newEventSubtitle.isEmpty ? nil : newEventSubtitle,
                startDate: eventStartDate,
                endDate: eventEndDate,
                locationName: pinnedLocationName.isEmpty ? nil : pinnedLocationName,
                photoData: selectedPhotoData
            )

            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d, h:mm a"
            let subtitle = newEventSubtitle.isEmpty
                ? "\(formatter.string(from: eventStartDate)) -> \(formatter.string(from: eventEndDate))"
                : "\(newEventSubtitle) · \(formatter.string(from: eventStartDate)) -> \(formatter.string(from: eventEndDate))"

            guard let pin = selectedPinCoordinate else { return }
            let item = NearbyItem(
                //id: UUID().uuidString,
                title: trimmedTitle,
                subtitle: subtitle,
                photoData: selectedPhotoData,
                coordinate: pin
            )
            nearbyItems.insert(item, at: 0)

            resetAddEventForm()
            isPresentingAddEvent = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetAddEventForm() {
        newEventTitle = ""
        newEventSubtitle = ""
        eventStartDate = Date()
        eventEndDate = Date().addingTimeInterval(3600)
        selectedPhotoData = nil
        selectedPinCoordinate = nil
        pinnedLocationName = ""
        showDatePicker = false
    }
}

