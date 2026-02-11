import SwiftUI
import SwiftData
import Combine

@MainActor
final class VoidManager: ObservableObject {
    @Published var data: VoidData

    private var context: ModelContext

    init(context: ModelContext) {
        self.context = context
        let descriptor = FetchDescriptor<VoidData>()
        if let existing = try? context.fetch(descriptor).first {
            self.data = existing
        } else {
            let new = VoidData()
            context.insert(new)
            try? context.save()
            self.data = new
        }
    }

    var sessionCount: Int {
        get { data.sessionCount }
        set { data.sessionCount = newValue; save() }
    }

    var totalSecondsInVoid: Int {
        get { data.totalSecondsInVoid }
        set { data.totalSecondsInVoid = newValue; objectWillChange.send() }
    }

    var selectedWallpaper: String {
        get { data.selectedWallpaper }
        set { data.selectedWallpaper = newValue; save() }
    }

    var totalWasted: Double {
        guard let start = data.subscriptionStartDate, data.isSubscribed else { return 0 }
        let months = max(1, Date().timeIntervalSince(start) / (30 * 24 * 3600))
        return months * 0.99
    }

    var daysSubscribed: Int {
        guard let start = data.subscriptionStartDate, data.isSubscribed else { return 0 }
        return max(0, Calendar.current.dateComponents([.day], from: start, to: Date()).day ?? 0)
    }

    func incrementSessionCount() {
        data.sessionCount += 1
        save()
    }

    @Published var secondsSinceLastSync: Int = 0

    func addSecond() {
        data.totalSecondsInVoid += 1
        secondsSinceLastSync += 1
        // Save locally every 30s
        if data.totalSecondsInVoid % 30 == 0 {
            save()
        }
        // Sync to CloudKit every 60s
        if secondsSinceLastSync >= 60 {
            let toSync = secondsSinceLastSync
            secondsSinceLastSync = 0
            Task {
                await CloudCounter.shared.addSeconds(toSync)
            }
        }
    }

    /// Call when app goes to background or view disappears
    func syncToCloud() {
        save()
        let toSync = secondsSinceLastSync
        secondsSinceLastSync = 0
        Task {
            await CloudCounter.shared.addSeconds(toSync)
        }
    }

    func activateSubscription() {
        data.isSubscribed = true
        if data.subscriptionStartDate == nil {
            data.subscriptionStartDate = Date()
        }
        save()
        NotificationManager.shared.scheduleDeadpanNotifications()
    }

    func deactivateSubscription() {
        data.isSubscribed = false
        save()
        NotificationManager.shared.cancelAll()
    }

    func save() {
        try? context.save()
        objectWillChange.send()
    }
}
