import SwiftUI
import WidgetKit

struct LongownWidget: Widget {
    let kind = "LongownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            Text(entry.title)
                .font(.caption)
                .minimumScaleFactor(0.6)
        }
        .configurationDisplayName("Longown")
        .description("Daily cost at a glance.")
        .supportedFamilies([.systemSmall])
    }
}

extension LongownWidget {
    struct Entry: TimelineEntry {
        let date: Date
        let title: String
    }

    struct Provider: TimelineProvider {
        func placeholder(in context: Context) -> Entry {
            Entry(date: Date(), title: "Longown")
        }

        func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
            completion(placeholder(in: context))
        }

        func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
            completion(Timeline(entries: [placeholder(in: context)], policy: .never))
        }
    }
}

@main
struct LongownWidgetBundle: WidgetBundle {
    var body: some Widget {
        LongownWidget()
    }
}
