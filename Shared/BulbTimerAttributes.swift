import ActivityKit
import Foundation

/// Le chrono de pose, dans la Dynamic Island et sur l'écran verrouillé.
struct BulbTimerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        let opensAt: Date
        let closesAt: Date
    }
}
