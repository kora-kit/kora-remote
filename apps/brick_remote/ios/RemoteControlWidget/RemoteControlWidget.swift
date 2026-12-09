import AppIntents
import SwiftUI
import WidgetKit

private let group = "group.dev.brick.brickRemote"

struct ControlEntry: TimelineEntry {
  let date: Date
  let title: String?
  let keys: Set<String>
  let status: String
}

struct ControlProvider: TimelineProvider {
  func placeholder(in context: Context) -> ControlEntry {
    ControlEntry(date: Date(), title: nil, keys: [], status: "")
  }

  func getSnapshot(in context: Context, completion: @escaping (ControlEntry) -> Void) {
    completion(read())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<ControlEntry>) -> Void) {
    completion(Timeline(entries: [read()], policy: .never))
  }

  private func read() -> ControlEntry {
    let data = UserDefaults(suiteName: group)
    let keys = (data?.string(forKey: "keys") ?? "").split(separator: ",").map(String.init)
    return ControlEntry(
      date: Date(),
      title: data?.string(forKey: "title"),
      keys: Set(keys),
      status: data?.string(forKey: "status") ?? ""
    )
  }
}

struct ControlKey {
  let id: String
  let symbol: String
  let label: LocalizedStringResource
}

private let controlKeys = [
  ControlKey(id: "power_toggle", symbol: "power", label: "Power"),
  ControlKey(id: "volume_down", symbol: "speaker.minus", label: "Volume down"),
  ControlKey(id: "volume_up", symbol: "speaker.plus", label: "Volume up"),
  ControlKey(id: "mute", symbol: "speaker.slash", label: "Mute"),
  ControlKey(id: "play_pause", symbol: "playpause", label: "Play or pause"),
]

struct ControlView: View {
  let entry: ControlEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(entry.title ?? String(localized: "Open Brick Remote and use a device"))
        .font(.headline)
        .lineLimit(1)
      if !entry.status.isEmpty {
        Text(entry.status)
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(2)
      }
      HStack {
        ForEach(controlKeys.filter { entry.keys.contains($0.id) }, id: \.id) { key in
          Button(
            intent: PressIntent(url: URL(string: "brickremote://press?key=\(key.id)"), appGroup: group)
          ) {
            Image(systemName: key.symbol)
              .frame(maxWidth: .infinity, minHeight: 44)
          }
          .accessibilityLabel(Text(key.label))
        }
      }
    }
    .containerBackground(.fill.tertiary, for: .widget)
  }
}

@main
struct RemoteControlWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "RemoteControlWidget", provider: ControlProvider()) { entry in
      ControlView(entry: entry)
    }
    .configurationDisplayName("Brick Remote keys")
    .description("Power, volume, mute and play for the device you used last")
    .supportedFamilies([.systemMedium])
  }
}
