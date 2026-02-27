//
//  Models.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/21/26.
//

import Foundation
import Combine
import MapKit

struct NearbyItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let photoData: Data?
    let coordinate: CLLocationCoordinate2D

    init(title: String, subtitle: String, photoData: Data? = nil, coordinate: CLLocationCoordinate2D = CLLocationCoordinate2D()) {
        self.title = title
        self.subtitle = subtitle
        self.photoData = photoData
        self.coordinate = coordinate
    }
}

struct FriendItem: Identifiable {
    let id = UUID()
    let handle: String
}

struct VibeEvent: Codable {
    var id: UUID?
    var createdBy: UUID
    var title: String
    var description: String?
    var startDate: Date
    var endDate: Date
    var locationName: String?
    var photoUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdBy = "created_by"
        case title
        case description
        case startDate = "start_date"
        case endDate = "end_date"
        case locationName = "location_name"
        case photoUrl = "photo_url"
    }
}
