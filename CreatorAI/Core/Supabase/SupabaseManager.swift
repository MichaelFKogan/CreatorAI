//
//  SupabaseManager.swift
//  CreatorAI
//
//  Centralized Supabase client loader using values from SupabaseConfig.plist
//

import Foundation

//#if canImport(Supabase)
import Supabase

final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient?

//    private init() {
//        if let (url, key) = SupabaseManager.readConfig() {
//            self.client = SupabaseClient(supabaseURL: url, supabaseKey: key)
//        } else {
//            // If config is missing, keep client nil so the app can still run without crashing
//            self.client = nil
//            NSLog("[Supabase] Warning: SupabaseConfig.plist missing or invalid. Skipping client initialization.")
//        }
//    }
    
    private init() {
        if let (url, key) = SupabaseManager.readConfig() {
            print("✅ Supabase URL: \(url)")
            print("✅ Supabase Key: \(key)")
            self.client = SupabaseClient(supabaseURL: url, supabaseKey: key)
        } else {
            self.client = nil
            print("❌ Failed to read SupabaseConfig.plist")
            NSLog("[Supabase] Warning: SupabaseConfig.plist missing or invalid. Skipping client initialization.")
        }
    }


    private static func readConfig() -> (URL, String)? {
        guard let configURL = Bundle.main.url(forResource: "SupabaseConfig", withExtension: "plist"),
              let data = try? Data(contentsOf: configURL),
              let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let urlString = dict["SUPABASE_URL"] as? String, !urlString.isEmpty,
              let key = dict["SUPABASE_ANON_KEY"] as? String, !key.isEmpty,
              let url = URL(string: urlString) else {
            return nil
        }
        return (url, key)
    }
}

//#else
//
//final class SupabaseManager {
//    static let shared = SupabaseManager()
//    let client: Any? = nil
//    private init() {}
//}
//
//#endif


