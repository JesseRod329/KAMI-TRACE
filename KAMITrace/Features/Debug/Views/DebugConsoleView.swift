import SwiftUI

struct DebugConsoleView: View {
    @ObservedObject var logger: DiagnosticsLogger
    let buildChannel: AppBuildChannel

    @State private var selectedLevel: DiagnosticLevel?

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Filter", selection: $selectedLevel) {
                    Text("All").tag(DiagnosticLevel?.none)
                    ForEach(DiagnosticLevel.allCases, id: \.self) { level in
                        Text(level.rawValue.capitalized).tag(DiagnosticLevel?.some(level))
                    }
                }
                .pickerStyle(.segmented)

                List(filteredEntries.reversed()) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.level.rawValue.uppercased())
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(color(for: entry.level))

                            Text(entry.category)
                                .font(.caption2)
                                .foregroundStyle(.secondary)

                            Spacer()

                            Text(entry.timestamp.formatted(date: .omitted, time: .standard))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Text(entry.message)
                            .font(.system(size: 13, weight: .regular, design: .monospaced))
                            .textSelection(.enabled)
                    }
                    .padding(.vertical, 4)
                }
                .listStyle(.plain)
                .accessibilityIdentifier("debugConsoleView")
            }
            .padding(.horizontal)
            .navigationTitle("Debug Console")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text(buildChannel.rawValue.uppercased())
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.thinMaterial)
                        .clipShape(Capsule())
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear") {
                        logger.clear()
                    }
                }
            }
        }
    }

    private var filteredEntries: [DebugLogEntry] {
        guard let selectedLevel else {
            return logger.entries
        }
        return logger.entries.filter { $0.level == selectedLevel }
    }

    private func color(for level: DiagnosticLevel) -> Color {
        switch level {
        case .debug:
            return .blue
        case .info:
            return .green
        case .warning:
            return .orange
        case .error:
            return .red
        }
    }
}
