// LocalCache.swift

import Foundation
import SwiftData

@MainActor
final class LocalCache {
    static let shared = LocalCache()

    let container: ModelContainer

    private init() {
        let schema = Schema([
            Restaurant.self,
            Review.self,
            UserProfile.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        // Crash on init failure — this is a programmer error, not a runtime condition.
        container = try! ModelContainer(for: schema, configurations: config)
    }

    var context: ModelContext {
        container.mainContext
    }

    // MARK: - Upsert helpers

    func upsertRestaurants(_ dtos: [RestaurantDTO]) {
        for dto in dtos {
            let model = dto.toModel()
            context.insert(model)
        }
        try? context.save()
    }

    func upsertProfile(_ dto: UserProfileDTO) {
        let model = dto.toModel()
        context.insert(model)
        try? context.save()
    }

    func upsertReview(_ dto: ReviewDTO) {
        let model = dto.toModel()
        context.insert(model)
        try? context.save()
    }

    // MARK: - Fetch helpers

    func fetchRestaurant(id: UUID) -> Restaurant? {
        let predicate = #Predicate<Restaurant> { $0.id == id }
        let descriptor = FetchDescriptor<Restaurant>(predicate: predicate)
        return try? context.fetch(descriptor).first
    }

    func fetchProfile(id: UUID) -> UserProfile? {
        let predicate = #Predicate<UserProfile> { $0.id == id }
        let descriptor = FetchDescriptor<UserProfile>(predicate: predicate)
        return try? context.fetch(descriptor).first
    }

    // MARK: - Clear

    func clearAll() {
        try? context.delete(model: Restaurant.self)
        try? context.delete(model: Review.self)
        try? context.delete(model: UserProfile.self)
        try? context.save()
    }
}
