import Foundation

struct BreakRecord: Codable {
    let timestamp: Date
    let duration: Double
    let completed: Bool
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}

class BreakHistory: ObservableObject {
    @Published private(set) var records: [BreakRecord] = []
    private let saveKey = "com.example.SaveEyes.breakHistory"
    
    init() {
        loadHistory()
    }
    
    func addRecord(duration: Double, completed: Bool) {
        let record = BreakRecord(timestamp: Date(), duration: duration, completed: completed)
        records.append(record)
        saveHistory()
    }
    
    func clearHistory() {
        records.removeAll()
        saveHistory()
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([BreakRecord].self, from: data) {
            records = decoded
        }
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    // Statistics
    var totalBreaks: Int { records.count }
    var completedBreaks: Int { records.filter { $0.completed }.count }
    var skippedBreaks: Int { records.filter { !$0.completed }.count }
    
    var completionRate: Double {
        guard totalBreaks > 0 else { return 0 }
        return Double(completedBreaks) / Double(totalBreaks) * 100
    }
}

