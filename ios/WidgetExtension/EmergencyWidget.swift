//
//  EmergencyWidget.swift
//  Wellness Widget Extension
//
//  Widget de emergencia para iOS con soporte para:
//  - Home Screen (iOS 14+)
//  - Lock Screen (iOS 16+)
//
//  Integrado con home_widget para comunicación con Flutter.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Bundle
@main
struct WellnessWidgetBundle: WidgetBundle {
    var body: some Widget {
        EmergencyWidget()
        if #available(iOS 16.0, *) {
            EmergencyLockScreenWidget()
        }
    }
}

// MARK: - App Group ID (debe coincidir con Flutter)
let appGroupId = "group.com.wellnessapp.mobile"

// MARK: - Shared Data Helper
struct WidgetDataHelper {
    static func getEmergencyNumber() -> String {
        let userDefaults = UserDefaults(suiteName: appGroupId)
        return userDefaults?.string(forKey: "emergency_number") ?? "911"
    }

    static func getEmergencyName() -> String {
        let userDefaults = UserDefaults(suiteName: appGroupId)
        return userDefaults?.string(forKey: "emergency_name") ?? "Emergencia"
    }
}

// MARK: - Home Screen Widget
struct EmergencyWidget: Widget {
    let kind: String = "EmergencyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EmergencyProvider()) { entry in
            EmergencyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Emergencia")
        .description("Botón de emergencia para llamadas rápidas")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Lock Screen Widget (iOS 16+)
@available(iOS 16.0, *)
struct EmergencyLockScreenWidget: Widget {
    let kind: String = "EmergencyLockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EmergencyProvider()) { entry in
            EmergencyLockScreenView(entry: entry)
        }
        .configurationDisplayName("Emergencia")
        .description("Acceso rápido a llamadas de emergencia")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

// MARK: - Timeline Provider
struct EmergencyProvider: TimelineProvider {
    func placeholder(in context: Context) -> EmergencyEntry {
        EmergencyEntry(
            date: Date(),
            emergencyNumber: "911",
            emergencyName: "Emergencia"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (EmergencyEntry) -> ()) {
        let entry = EmergencyEntry(
            date: Date(),
            emergencyNumber: WidgetDataHelper.getEmergencyNumber(),
            emergencyName: WidgetDataHelper.getEmergencyName()
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let currentDate = Date()
        let entry = EmergencyEntry(
            date: currentDate,
            emergencyNumber: WidgetDataHelper.getEmergencyNumber(),
            emergencyName: WidgetDataHelper.getEmergencyName()
        )

        // Actualizar cada 15 minutos
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Timeline Entry
struct EmergencyEntry: TimelineEntry {
    let date: Date
    let emergencyNumber: String
    let emergencyName: String
}

// MARK: - Home Screen Widget View
struct EmergencyWidgetEntryView: View {
    var entry: EmergencyProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallEmergencyView(entry: entry)
        case .systemMedium:
            MediumEmergencyView(entry: entry)
        default:
            SmallEmergencyView(entry: entry)
        }
    }
}

// MARK: - Lock Screen Widget Views (iOS 16+)
@available(iOS 16.0, *)
struct EmergencyLockScreenView: View {
    var entry: EmergencyEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            CircularEmergencyView(entry: entry)
        case .accessoryRectangular:
            RectangularEmergencyView(entry: entry)
        case .accessoryInline:
            InlineEmergencyView(entry: entry)
        default:
            CircularEmergencyView(entry: entry)
        }
    }
}

@available(iOS 16.0, *)
struct CircularEmergencyView: View {
    let entry: EmergencyEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 20))
                Text("SOS")
                    .font(.system(size: 10, weight: .bold))
            }
        }
        .widgetURL(URL(string: "wellnessapp://emergency?call=\(entry.emergencyNumber)"))
    }
}

@available(iOS 16.0, *)
struct RectangularEmergencyView: View {
    let entry: EmergencyEntry

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 24))
            VStack(alignment: .leading) {
                Text(entry.emergencyName)
                    .font(.system(size: 14, weight: .bold))
                Text(entry.emergencyNumber)
                    .font(.system(size: 12))
            }
            Spacer()
        }
        .widgetURL(URL(string: "wellnessapp://emergency?call=\(entry.emergencyNumber)"))
    }
}

@available(iOS 16.0, *)
struct InlineEmergencyView: View {
    let entry: EmergencyEntry

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
            Text("Emergencia: \(entry.emergencyNumber)")
        }
        .widgetURL(URL(string: "wellnessapp://emergency?call=\(entry.emergencyNumber)"))
    }
}

// MARK: - Small Widget View
struct SmallEmergencyView: View {
    let entry: EmergencyEntry

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 220/255, green: 38/255, blue: 38/255),
                    Color(red: 185/255, green: 28/255, blue: 28/255)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.white)

                Text(entry.emergencyNumber)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text(entry.emergencyName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding()
        }
        .widgetURL(URL(string: "wellnessapp://emergency?call=\(entry.emergencyNumber)"))
    }
}

// MARK: - Medium Widget View
struct MediumEmergencyView: View {
    let entry: EmergencyEntry

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 220/255, green: 38/255, blue: 38/255),
                    Color(red: 185/255, green: 28/255, blue: 28/255)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            HStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)

                VStack(alignment: .leading, spacing: 8) {
                    Text(entry.emergencyName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)

                    Text(entry.emergencyNumber)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text("Toca para llamar")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()
            }
            .padding()
        }
        .widgetURL(URL(string: "wellnessapp://emergency?call=\(entry.emergencyNumber)"))
    }
}

// MARK: - Previews
struct EmergencyWidget_Previews: PreviewProvider {
    static var previews: some View {
        let entry = EmergencyEntry(
            date: Date(),
            emergencyNumber: "911",
            emergencyName: "Emergencia"
        )

        EmergencyWidgetEntryView(entry: entry)
            .previewContext(WidgetPreviewContext(family: .systemSmall))

        EmergencyWidgetEntryView(entry: entry)
            .previewContext(WidgetPreviewContext(family: .systemMedium))

        if #available(iOS 16.0, *) {
            EmergencyLockScreenView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .accessoryCircular))

            EmergencyLockScreenView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .accessoryRectangular))
        }
    }
}
