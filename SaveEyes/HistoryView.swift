import SwiftUI

struct HistoryView: View {
    @ObservedObject var history: BreakHistory
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("Break History")
                    .font(.headline)
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.bottom, 8)

            // Statistics
            HStack(spacing: 20) {
                StatBox(title: "Total", value: history.totalBreaks)
                StatBox(title: "Completed", value: history.completedBreaks, color: Color(red: 0.1, green: 0.5, blue: 0.2))
                StatBox(title: "Skipped", value: history.skippedBreaks, color: Color(red: 0.9, green: 0.5, blue: 0.1))
            }

            // Completion rate
            VStack(alignment: .leading, spacing: 4) {
                Text("Completion Rate")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.secondary.opacity(0.2))
                            .frame(height: 8)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(red: 0.1, green: 0.5, blue: 0.2))
                            .frame(width: geometry.size.width * min(history.completionRate / 100, 1), height: 8)
                    }
                }
                .frame(height: 8)

                Text("\(Int(history.completionRate))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)

            // History list
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(history.records.indices.reversed(), id: \.self) { index in
                        let record = history.records[index]
                        HStack {
                            Image(systemName: record.completed ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(record.completed ?
                                    Color(red: 0.1, green: 0.5, blue: 0.2) :
                                    Color(red: 0.9, green: 0.5, blue: 0.1))

                            VStack(alignment: .leading) {
                                Text(record.formattedTime)
                                    .font(.system(.body, design: .monospaced))
                                Text("\(Int(record.duration))s break")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }

            // Clear button
            Button(action: history.clearHistory) {
                Text("Clear History")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .padding()
        .frame(width: 300)
    }
}

struct StatBox: View {
    let title: String
    let value: Int
    var color: Color = .primary

    var body: some View {
        VStack {
            Text("\(value)")
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 80)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(8)
    }
}

