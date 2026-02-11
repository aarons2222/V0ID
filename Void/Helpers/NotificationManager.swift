import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let messages = [
        "Your nothing is still here.",
        "You've wasted another £0.99. Congratulations.",
        "Reminder: You're paying for this.",
        "Void misses you. (Not really.)",
        "Your nothing has been upgraded to... nothing.",
        "Don't forget to not use the app today.",
        "Nothing new to report. As designed.",
        "Your subscription to nothing renews soon. You're welcome.",
        "Take a moment to appreciate what you're not getting.",
        "This notification cost you approximately £0.006.",
        "Still here. Still nothing.",
        "Achievement idea: Keep paying for nothing longer.",
        "Fun fact: You could have bought something. You didn't.",
        "The void stares back. It has nothing to say.",
        "Your nothing is performing as expected.",
    ]

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func scheduleDeadpanNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        // Schedule 2 random notifications per day for the next 7 days
        for day in 0..<7 {
            for i in 0..<2 {
                let content = UNMutableNotificationContent()
                content.title = "Void"
                content.body = messages.randomElement() ?? "Nothing."
                content.sound = .default

                let hour = i == 0 ? Int.random(in: 9...13) : Int.random(in: 15...20)
                let minute = Int.random(in: 0...59)

                var dateComponents = DateComponents()
                dateComponents.calendar = Calendar.current
                let targetDate = Calendar.current.date(byAdding: .day, value: day, to: Date()) ?? Date()
                let components = Calendar.current.dateComponents([.year, .month, .day], from: targetDate)
                dateComponents.year = components.year
                dateComponents.month = components.month
                dateComponents.day = components.day
                dateComponents.hour = hour
                dateComponents.minute = minute

                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "void-\(day)-\(i)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
