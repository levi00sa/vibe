//
//  EventManager.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/27/26.
//
import Foundation
import Supabase
import Combine

@MainActor
class EventManager: ObservableObject {
    private let client = supabase
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    // MARK: - Save Event
    func saveEvent(
        title: String,
        description: String?,
        startDate: Date,
        endDate: Date,
        locationName: String?,
        photoData: Data?
    ) async throws {
        guard let userId = client.auth.currentUser?.id else {
            throw EventError.notAuthenticated
        }

        isLoading = true
        defer { isLoading = false }
        
        // 1. Upload photo if provided
        var photoUrl: String? = nil
        if let photoData {
            let fileName = "\(userId)/\(UUID().uuidString).jpg"
            try await client.storage
                .from("event-photos")
                .upload(fileName, data: photoData, options: FileOptions(contentType: "image/jpeg"))
            
            photoUrl = try client.storage
                .from("event-photos")
                .getPublicURL(path: fileName)
                .absoluteString
        }
        
        // 2. Insert event row
        let event = VibeEvent(
            createdBy: userId,
            title: title,
            description: description,
            startDate: startDate,
            endDate: endDate,
            locationName: locationName,
            photoUrl: photoUrl
        )
        
        try await client
            .from("events")
            .insert(event)
            .execute()
    }
    
    // MARK: - Fetch Nearby Events
    func fetchEvents() async throws -> [VibeEvent] {
        let response: [VibeEvent] = try await client
            .from("events")
            .select()
            .order("start_date", ascending: true)
            .execute()
            .value
        
        return response
    }
    
    // MARK: - Delete Event
    func deleteEvent(id: UUID) async throws {
        try await client
            .from("events")
            .delete()
            .eq("id", value: id)
            .execute()
    }
}

enum EventError: LocalizedError {
    case notAuthenticated
    case uploadFailed
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "You must be logged in to post an event."
        case .uploadFailed:     return "Photo upload failed. Please try again."
        }
    }
}
