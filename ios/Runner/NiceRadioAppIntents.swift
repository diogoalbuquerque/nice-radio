// Siri, Shortcuts and Voice Control entry points (App Intents, iOS 16+).
//
// WHY this exists: lets a person run the radio without touching the screen —
// "Ei Siri, tocar Nice Radio", or a Shortcuts automation such as "every
// morning at 7, play the radio of Bahia". Each intent only *queues a
// command* on `NiceRadioCommandBridge`; the real work (picking the station,
// switching the state, playing) happens in Dart, in
// lib/providers/voice_commands_provider.dart, so Android and iOS behave
// identically. AppDelegate.swift forwards the queue to Flutter.
//
// `openAppWhenRun = true` on the intents that start playback or switch
// state: the app process must be alive to own the audio session, and
// launching it from the background is exactly what this flag does. Pausing
// and skipping don't need to open the app.
//
// Choosing a state by voice was deliberately dropped (not needed); the
// state still comes from the app's own settings.
// Source strings are English (the project's development region, so also the
// fallback). Portuguese and Spanish live in Localizable.xcstrings and, for the
// Siri phrases, <lang>.lproj/AppShortcuts.strings (one key per English phrase).
import AppIntents
import Foundation

/// Command queue shared by every intent and AppDelegate. Dart pulls it via
/// the "com.nice.radio/commands" channel (see voice_command_service.dart
/// for why pull, not push). Main-thread only.
final class NiceRadioCommandBridge {
  static let shared = NiceRadioCommandBridge()

  /// Set by AppDelegate once the Flutter channel exists.
  var notify: (() -> Void)?
  private var pending: [[String: String]] = []

  func enqueue(_ command: [String: String]) {
    DispatchQueue.main.async {
      self.pending.append(command)
      self.notify?()
    }
  }

  func takePending() -> [[String: String]] {
    let commands = pending
    pending = []
    return commands
  }
}

/// Stations the Dart side caches (current state only, already in dial
/// order, each name like "RJ - 98,1 FM - O Dia"), so Siri can offer and
/// match them. See `VoiceCommandService.cacheStations`.
let niceRadioStationsDefaultsKey = "nice_radio_station_list"

@available(iOS 16.0, *)
struct PlayRadioIntent: AppIntent {
  static var title: LocalizedStringResource = "Play radio"
  static var description = IntentDescription("Plays the last station you listened to.")
  static var openAppWhenRun: Bool = true

  func perform() async throws -> some IntentResult & ProvidesDialog {
    NiceRadioCommandBridge.shared.enqueue(["action": "play"])
    return .result(dialog: "Playing the radio")
  }
}

@available(iOS 16.0, *)
struct PauseRadioIntent: AppIntent {
  static var title: LocalizedStringResource = "Pause radio"
  static var description = IntentDescription("Pauses the radio that is playing.")

  func perform() async throws -> some IntentResult & ProvidesDialog {
    NiceRadioCommandBridge.shared.enqueue(["action": "pause"])
    return .result(dialog: "Radio paused")
  }
}

@available(iOS 16.0, *)
struct NextStationIntent: AppIntent {
  static var title: LocalizedStringResource = "Next station"
  static var description = IntentDescription("Skips to the next station in the list.")

  func perform() async throws -> some IntentResult & ProvidesDialog {
    NiceRadioCommandBridge.shared.enqueue(["action": "next"])
    return .result(dialog: "Next station")
  }
}

@available(iOS 16.0, *)
struct PreviousStationIntent: AppIntent {
  static var title: LocalizedStringResource = "Previous station"
  static var description = IntentDescription("Goes back to the previous station in the list.")

  func perform() async throws -> some IntentResult & ProvidesDialog {
    NiceRadioCommandBridge.shared.enqueue(["action": "previous"])
    return .result(dialog: "Previous station")
  }
}

@available(iOS 16.0, *)
struct PlayStationIntent: AppIntent {
  static var title: LocalizedStringResource = "Play a station"
  static var description = IntentDescription("Plays a station from your state, by name.")
  static var openAppWhenRun: Bool = true

  @Parameter(title: "Station", requestValueDialog: "Which station?")
  var station: StationEntity

  static var parameterSummary: some ParameterSummary {
    Summary("Play \(\.$station)")
  }

  func perform() async throws -> some IntentResult & ProvidesDialog {
    NiceRadioCommandBridge.shared.enqueue(["action": "playStation", "stationId": station.id])
    return .result(dialog: "Playing \(station.name)")
  }
}

@available(iOS 16.0, *)
struct StationEntity: AppEntity {
  static var typeDisplayRepresentation: TypeDisplayRepresentation = "Station"
  static var defaultQuery = StationQuery()

  var id: String
  var name: String

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(name)")
  }
}

@available(iOS 16.0, *)
struct StationQuery: EntityStringQuery {
  private func all() -> [StationEntity] {
    let stored = UserDefaults.standard.array(forKey: niceRadioStationsDefaultsKey) as? [[String: String]] ?? []
    return stored.compactMap { item in
      guard let id = item["id"], let name = item["name"] else { return nil }
      return StationEntity(id: id, name: name)
    }
  }

  func entities(for identifiers: [String]) async throws -> [StationEntity] {
    all().filter { identifiers.contains($0.id) }
  }

  func entities(matching string: String) async throws -> [StationEntity] {
    let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
    return all().filter { $0.name.range(of: string, options: options) != nil }
  }

  func suggestedEntities() async throws -> [StationEntity] {
    all()
  }
}

@available(iOS 16.0, *)
struct NiceRadioShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: PlayRadioIntent(),
      phrases: [
        "Play \(.applicationName)",
        "Turn on \(.applicationName)",
        "Play the radio on \(.applicationName)",
      ],
      shortTitle: "Play radio",
      systemImageName: "play.circle.fill"
    )
    AppShortcut(
      intent: PauseRadioIntent(),
      phrases: [
        "Pause \(.applicationName)",
        "Stop \(.applicationName)",
        "Turn off \(.applicationName)",
        "Pause the radio on \(.applicationName)",
      ],
      shortTitle: "Pause radio",
      systemImageName: "pause.circle.fill"
    )
    AppShortcut(
      intent: NextStationIntent(),
      phrases: [
        "Next station on \(.applicationName)",
        "Change station on \(.applicationName)",
      ],
      shortTitle: "Next station",
      systemImageName: "forward.circle.fill"
    )
    AppShortcut(
      intent: PreviousStationIntent(),
      phrases: [
        "Previous station on \(.applicationName)",
      ],
      shortTitle: "Previous station",
      systemImageName: "backward.circle.fill"
    )
    AppShortcut(
      intent: PlayStationIntent(),
      phrases: [
        "Play \(\.$station) on \(.applicationName)",
      ],
      shortTitle: "Play a station",
      systemImageName: "dot.radiowaves.left.and.right"
    )
  }
}
