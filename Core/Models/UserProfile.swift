// UserProfile.swift

import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var displayName: String?
    var avatarUrl: String?
    var dietaryNotes: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID,
        displayName: String? = nil,
        avatarUrl: String? = nil,
        dietaryNotes: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.displayName = displayName
        self.avatarUrl = avatarUrl
        self.dietaryNotes = dietaryNotes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - DTO

struct UserProfileDTO: Codable {
    let id: UUID
    let displayName: String?
    let avatarUrl: String?
    let dietaryNotes: String?
    let createdAt: Date
    let updatedAt: Date

    func toModel() -> UserProfile {
        UserProfile(
            id: id,
            displayName: displayName,
            avatarUrl: avatarUrl,
            dietaryNotes: dietaryNotes,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

struct UserProfileUpdate: Encodable {
    var displayName: String?
    var avatarUrl: String?
    var dietaryNotes: String?
}
