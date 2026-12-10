import AppIntents
import Foundation
import home_widget

@available(iOS 17, *)
public struct PressIntent: AppIntent {
  static public var title: LocalizedStringResource = "Press a remote key"
  static public var isDiscoverable = false

  @Parameter(title: "Key")
  var url: URL?

  @Parameter(title: "Group")
  var appGroup: String?

  public init() {}

  public init(url: URL?, appGroup: String) {
    self.url = url
    self.appGroup = appGroup
  }

  public func perform() async throws -> some IntentResult {
    guard let group = appGroup else { return .result() }
    await HomeWidgetBackgroundWorker.run(url: url, appGroup: group)
    return .result()
  }
}

@available(iOS 17, *)
@available(iOSApplicationExtension, unavailable)
extension PressIntent: ForegroundContinuableIntent {}
