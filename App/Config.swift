// Config.swift
// ⚠️  This file contains secrets — add to .gitignore before first commit.
//    Never commit real keys to source control.

import Foundation

enum Config {
    // MARK: - Supabase
    static let supabaseURL = "TODO"      // e.g. "https://xxxx.supabase.co"
    static let supabaseAnonKey = "TODO"  // Project anon/public key

    // MARK: - Feature flags
    static let googlePlacesCacheFunctionName = "google-places-cache"
}
