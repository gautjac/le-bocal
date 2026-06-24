import Foundation
import OSLog

/// Thin namespace over `os.Logger` so call sites read `Log.app.info(...)`.
enum Log {
    private static let subsystem = "app.atelier.lebocal"

    static let app = Logger(subsystem: subsystem, category: "app")
    static let store = Logger(subsystem: subsystem, category: "store")
    static let hotkey = Logger(subsystem: subsystem, category: "hotkey")
    static let nudge = Logger(subsystem: subsystem, category: "nudge")
}
