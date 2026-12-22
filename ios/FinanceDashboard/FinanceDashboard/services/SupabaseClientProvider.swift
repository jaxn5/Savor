import Foundation
import Supabase

enum SupabaseConfigurationError: LocalizedError {
    case missingURL
    case invalidURL
    case missingPublishableKey

    var errorDescription: String? {
        switch self {
        case .missingURL:
            return "Set SUPABASE_URL in the app's Supabase.xcconfig file."
        case .invalidURL:
            return "SUPABASE_URL must be a valid HTTP or HTTPS URL."
        case .missingPublishableKey:
            return "Set SUPABASE_PUBLISHABLE_KEY in the app's Supabase.xcconfig file."
        }
    }
}

enum SupabaseClientProvider {
    static func makeClient(bundle: Bundle = .main) throws -> SupabaseClient {
        guard
            let urlValue = bundle.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
            !urlValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            throw SupabaseConfigurationError.missingURL
        }

        guard
            let url = URL(string: urlValue),
            let scheme = url.scheme?.lowercased(),
            ["http", "https"].contains(scheme),
            url.host != nil
        else {
            throw SupabaseConfigurationError.invalidURL
        }

        guard
            let publishableKey = bundle.object(forInfoDictionaryKey: "SUPABASE_PUBLISHABLE_KEY") as? String,
            !publishableKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            !publishableKey.hasPrefix("REPLACE_WITH")
        else {
            throw SupabaseConfigurationError.missingPublishableKey
        }

        return SupabaseClient(
            supabaseURL: url,
            supabaseKey: publishableKey,
            options: SupabaseClientOptions(
                auth: .init(flowType: .pkce)
            )
        )
    }
}
