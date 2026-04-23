// SupabaseService.swift

import Foundation
import Supabase

@MainActor
final class SupabaseService {
    static let shared = SupabaseService()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: Config.supabaseURL)!,
            supabaseKey: Config.supabaseAnonKey
        )
    }

    // MARK: - JSON Decoder

    static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    // MARK: - Auth

    func signInWithEmail(email: String, password: String) async throws -> Session {
        try await client.auth.signIn(email: email, password: password)
    }

    func signUpWithEmail(email: String, password: String, displayName: String) async throws -> AuthResponse {
        try await client.auth.signUp(
            email: email,
            password: password,
            data: ["full_name": .string(displayName)]
        )
    }

    func signInWithApple(idToken: String, nonce: String) async throws -> Session {
        try await client.auth.signInWithIdToken(
            credentials: .init(provider: .apple, idToken: idToken, nonce: nonce)
        )
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    var currentSession: Session? {
        get async { try? await client.auth.session }
    }

    // MARK: - Profile

    func fetchProfile(userId: UUID) async throws -> UserProfileDTO {
        try await client
            .from("profiles")
            .select()
            .eq("id", value: userId.uuidString)
            .single()
            .execute()
            .value(using: Self.decoder)
    }

    func updateProfile(_ update: UserProfileUpdate, userId: UUID) async throws {
        try await client
            .from("profiles")
            .update(update)
            .eq("id", value: userId.uuidString)
            .execute()
    }

    // MARK: - Restaurants

    func fetchNearby(lat: Double, lng: Double, radiusM: Double = 5000) async throws -> [RestaurantDTO] {
        try await client
            .rpc("restaurants_nearby", params: [
                "lat": AnyJSON.double(lat),
                "lng": AnyJSON.double(lng),
                "radius_m": AnyJSON.double(radiusM),
            ])
            .execute()
            .value(using: Self.decoder)
    }

    // MARK: - Reviews

    func fetchReviews(restaurantId: UUID) async throws -> [ReviewDTO] {
        try await client
            .from("reviews")
            .select()
            .eq("restaurant_id", value: restaurantId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value(using: Self.decoder)
    }

    func insertReview(_ insert: ReviewInsert) async throws -> ReviewDTO {
        try await client
            .from("reviews")
            .insert(insert)
            .select()
            .single()
            .execute()
            .value(using: Self.decoder)
    }

    func deleteReview(id: UUID) async throws {
        try await client
            .from("reviews")
            .delete()
            .eq("id", value: id.uuidString)
            .execute()
    }

    // MARK: - Favorites

    func fetchFavoriteIds(userId: UUID) async throws -> [UUID] {
        struct Row: Decodable { let restaurantId: UUID }
        let rows: [Row] = try await client
            .from("favorites")
            .select("restaurant_id")
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value(using: Self.decoder)
        return rows.map(\.restaurantId)
    }

    func addFavorite(userId: UUID, restaurantId: UUID) async throws {
        struct Payload: Encodable {
            let userId: UUID
            let restaurantId: UUID
        }
        try await client
            .from("favorites")
            .insert(Payload(userId: userId, restaurantId: restaurantId))
            .execute()
    }

    func removeFavorite(userId: UUID, restaurantId: UUID) async throws {
        try await client
            .from("favorites")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("restaurant_id", value: restaurantId.uuidString)
            .execute()
    }

    // MARK: - Google Places cache

    func fetchPlacesCache(placeId: String) async throws -> Data {
        try await client.functions.invoke(
            Config.googlePlacesCacheFunctionName,
            options: .init(body: ["place_id": placeId])
        )
    }

    // MARK: - Account deletion (TODO: implement delete-account Edge Function)
    func deleteAccount() async throws {
        // TODO: invoke `delete-account` Edge Function when implemented
        throw URLError(.unsupportedURL)
    }
}

// MARK: - AnyJSON helpers

extension AnyJSON {
    static func double(_ v: Double) -> AnyJSON { .number(NSNumber(value: v)) }
}
