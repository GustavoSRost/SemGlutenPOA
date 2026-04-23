// Review.swift

import Foundation
import SwiftData

@Model
final class Review {
    @Attribute(.unique) var id: UUID
    var restaurantId: UUID
    var userId: UUID
    var rating: Int
    var body: String?
    var visitedAt: Date?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        restaurantId: UUID,
        userId: UUID,
        rating: Int,
        body: String? = nil,
        visitedAt: Date? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.restaurantId = restaurantId
        self.userId = userId
        self.rating = rating
        self.body = body
        self.visitedAt = visitedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - DTO

struct ReviewDTO: Codable {
    let id: UUID
    let restaurantId: UUID
    let userId: UUID
    let rating: Int
    let body: String?
    let visitedAt: Date?
    let createdAt: Date
    let updatedAt: Date

    func toModel() -> Review {
        Review(
            id: id,
            restaurantId: restaurantId,
            userId: userId,
            rating: rating,
            body: body,
            visitedAt: visitedAt,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

struct ReviewInsert: Encodable {
    let restaurantId: UUID
    let userId: UUID
    let rating: Int
    let body: String?
    let visitedAt: Date?
}
