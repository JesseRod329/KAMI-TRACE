import Foundation

enum AppBuildChannel: String {
    case debug
    case testFlight
    case release

    static var current: AppBuildChannel {
        if let configured = Bundle.main.object(
            forInfoDictionaryKey: "KAMITraceBuildChannel"
        ) as? String,
           let channel = AppBuildChannel(rawValue: configured) {
            return channel
        }

        #if DEBUG
        return .debug
        #else
        return .release
        #endif
    }

    static func detect(isDebug: Bool, receiptLastPathComponent: String?) -> AppBuildChannel {
        if isDebug { return .debug }
        if receiptLastPathComponent == "sandboxReceipt" { return .testFlight }
        return .release
    }

    var allowsDebugConsole: Bool {
        self != .release
    }
}
