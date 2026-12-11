import WidgetKit
import SwiftUI

struct HorizonMetricsEntry: TimelineEntry {
    let date: Date
    let breathScore: Int
    let streakDays: Int
    let todayMinutes: Int
    let dailyGoalMinutes: Int
    let nextReminder: String
}

struct HorizonProvider: TimelineProvider {
    private let suiteName = "group.com.example.appHorizon"

    func placeholder(in context: Context) -> HorizonMetricsEntry {
        HorizonMetricsEntry(date: Date(), breathScore: 54, streakDays: 3, todayMinutes: 5, dailyGoalMinutes: 5, nextReminder: "9:00 AM")
    }

    func getSnapshot(in context: Context, completion: @escaping (HorizonMetricsEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HorizonMetricsEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> HorizonMetricsEntry {
        let defaults = UserDefaults(suiteName: suiteName)
        return HorizonMetricsEntry(
            date: Date(),
            breathScore: defaults?.integer(forKey: "breathScore") ?? 0,
            streakDays: defaults?.integer(forKey: "streakDays") ?? 0,
            todayMinutes: defaults?.integer(forKey: "todayMinutes") ?? 0,
            dailyGoalMinutes: max(1, defaults?.integer(forKey: "dailyGoalMinutes") ?? 5),
            nextReminder: defaults?.string(forKey: "nextReminder") ?? "Not set"
        )
    }
}

struct HorizonWidgetEntryView: View {
    var entry: HorizonProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.13, blue: 0.36),
                    Color(red: 0.10, green: 0.14, blue: 0.25),
                    Color(red: 0.14, green: 0.10, blue: 0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("h  HORIZON")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color(red: 0.79, green: 0.84, blue: 0.97))
                    Spacer()
                    Text("\(entry.streakDays)d")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(red: 0.96, green: 0.63, blue: 0.29))
                }
                Spacer()
                Text(entry.breathScore > 0 ? "\(entry.breathScore)" : "--")
                    .font(.system(size: family == .systemSmall ? 34 : 40, weight: .bold))
                    .foregroundColor(.white)
                Text("Breath Score · \(entry.todayMinutes)/\(entry.dailyGoalMinutes)m")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color(red: 0.95, green: 0.83, blue: 0.72))
            }
            .padding(14)
        }
        .containerBackground(.clear, for: .widget)
    }
}

@main
struct HorizonWidgets: Widget {
    let kind: String = "HorizonBreathScoreWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HorizonProvider()) { entry in
            HorizonWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Horizon Breath Score")
        .description("View your calibrated Breath Score, streak, and daily minutes.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}
