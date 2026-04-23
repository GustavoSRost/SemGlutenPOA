// Restaurant.swift

import Foundation
import SwiftData

@Model
final class Restaurant {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var googlePlaceId: String
    var name: String
    var address: String?
    /// Projected from PostGIS geography via ST_Y(location::geometry)
    var latitude: Double
    /// Projected from PostGIS geography via ST_X(location::geometry)
    var longitude: Double
    var phone: String?
    var website: String?
    var priceLevel: Int?
    var googleRating: Double?
    var isDedicatedGF: Bool
    var hasGFMenu: Bool
    var hasGFOptions: Bool
    var isVerified: Bool
    var createdAt: Date
    var updatedAt: Date

    // Transient — populated by restaurants_nearby, not persisted
    @Transient var distanceMeters: Double?

    init(
        id: UUID = UUID(),
        googlePlaceId: String,
        name: String,
        address: String? = nil,
        latitude: Double,
        longitude: Double,
        phone: String? = nil,
        website: String? = nil,
        priceLevel: Int? = nil,
        googleRating: Double? = nil,
        isDedicatedGF: Bool = false,
        hasGFMenu: Bool = false,
        hasGFOptions: Bool = false,
        isVerified: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.googlePlaceId = googlePlaceId
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.phone = phone
        self.website = website
        self.priceLevel = priceLevel
        self.googleRating = googleRating
        self.isDedicatedGF = isDedicatedGF
        self.hasGFMenu = hasGFMenu
        self.hasGFOptions = hasGFOptions
        self.isVerified = isVerified
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - DTO (matches restaurants_nearby return columns)

struct RestaurantDTO: Decodable {
    let id: UUID
    let googlePlaceId: String
    let name: String
    let address: String?
    let latitude: Double
    let longitude: Double
    let phone: String?
    let website: String?
    let priceLevel: Int?
    let googleRating: Double?
    let isDedicatedGF: Bool
    let hasGFMenu: Bool
    let hasGFOptions: Bool
    let isVerified: Bool
    let distanceM: Double?
    let createdAt: Date
    let updatedAt: Date

    func toModel() -> Restaurant {
        let r = Restaurant(
            id: id,
            googlePlaceId: googlePlaceId,
            name: name,
            address: address,
            latitude: latitude,
            longitude: longitude,
            phone: phone,
            website: website,
            priceLevel: priceLevel,
            googleRating: googleRating,
            isDedicatedGF: isDedicatedGF,
            hasGFMenu: hasGFMenu,
            hasGFOptions: hasGFOptions,
            isVerified: isVerified,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
        r.distanceMeters = distanceM
        return r
    }
}
