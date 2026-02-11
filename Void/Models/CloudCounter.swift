import CloudKit
import Combine
import SwiftUI

@MainActor
final class CloudCounter: ObservableObject {
    static let shared = CloudCounter()

    @Published var globalSecondsWasted: Int = 0

    private let container = CKContainer(identifier: "iCloud.co.uk.strickland.App")
    private let recordType = "GlobalStats"
    private let recordName = "totalSecondsWasted"

    private init() {}

    /// Fetch the global counter
    func fetch() async {
        let db = container.publicCloudDatabase
        let recordID = CKRecord.ID(recordName: recordName)
        do {
            let record = try await db.record(for: recordID)
            globalSecondsWasted = record["total"] as? Int ?? 0
        } catch let error as CKError where error.code == .unknownItem {
            globalSecondsWasted = 0
        } catch {
            print("CloudKit fetch error: \(error)")
        }
    }

    /// Add seconds to the global counter atomically
    func addSeconds(_ seconds: Int) async {
        guard seconds > 0 else { return }
        let db = container.publicCloudDatabase
        let recordID = CKRecord.ID(recordName: recordName)

        do {
            let record: CKRecord
            do {
                record = try await db.record(for: recordID)
            } catch let error as CKError where error.code == .unknownItem {
                let newRecord = CKRecord(recordType: recordType, recordID: recordID)
                newRecord["total"] = seconds as CKRecordValue
                try await db.save(newRecord)
                globalSecondsWasted = seconds
                return
            }
            let current = record["total"] as? Int ?? 0
            record["total"] = (current + seconds) as CKRecordValue
            try await db.save(record)
            globalSecondsWasted = current + seconds
        } catch {
            print("CloudKit save error: \(error)")
        }
    }

    /// Update to ensure global is at least this user's total
    func syncUserTotal(_ localTotal: Int) async {
        await fetch()
        if localTotal > globalSecondsWasted {
            let diff = localTotal - globalSecondsWasted
            await addSeconds(diff)
        }
    }

    /// Formatted global time string
    var formattedGlobalTime: String {
        let total = globalSecondsWasted
        let days = total / 86400
        let hours = (total % 86400) / 3600
        let minutes = (total % 3600) / 60

        if days > 0 {
            return "\(days)d \(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "\(total)s"
        }
    }
}
