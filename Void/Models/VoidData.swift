import SwiftData
import Foundation

@Model
final class VoidData {
    var isSubscribed: Bool = false
    var subscriptionStartDate: Date?
    var sessionCount: Int = 0
    var totalSecondsInVoid: Int = 0
    var selectedWallpaper: String = "abyss"
    var hasSeenOnboarding: Bool = false

    init() {}
}
