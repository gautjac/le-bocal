import Foundation
import SwiftData

/// The single shared SwiftData container for Le Bocal. Fully local — stored on disk in the
/// app's Application Support, no CloudKit, no network. One container, shared by the main
/// window, the menu bar, and the floating capture panel.
enum BocalStore {
    static let shared: ModelContainer = {
        let schema = Schema([Idee.self])
        let config = ModelConfiguration(
            "LeBocal",
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )
        do {
            let container = try ModelContainer(for: schema, configurations: config)
            Log.store.info("BocalStore container ready (local).")
            return container
        } catch {
            Log.store.error("Failed to build persistent store, falling back to in-memory: \(error.localizedDescription, privacy: .public)")
            // A persistence failure should never crash the app — degrade to in-memory.
            let memConfig = ModelConfiguration("LeBocal-mem", schema: schema, isStoredInMemoryOnly: true)
            // swiftlint:disable:next force_try
            return try! ModelContainer(for: schema, configurations: memConfig)
        }
    }()
}
