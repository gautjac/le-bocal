import Foundation
import SwiftUI

/// App-wide preferences, all backed by `UserDefaults` so they survive launches and are
/// readable from any window or the panel. Observable so SwiftUI views react live.
@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @AppStorage("lebocal.weightOlder") var weightOlder: Bool = true {
        willSet { objectWillChange.send() }
    }

    @AppStorage("lebocal.sundayNudge") var sundayNudge: Bool = false {
        willSet { objectWillChange.send() }
    }

    @AppStorage("lebocal.hasOnboarded") var hasOnboarded: Bool = false {
        willSet { objectWillChange.send() }
    }

    @AppStorage("lebocal.reduceMotionOverride") var reduceMotionOverride: Bool = false {
        willSet { objectWillChange.send() }
    }

    private init() {}
}
