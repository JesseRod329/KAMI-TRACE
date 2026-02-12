import Foundation

enum CaptureResult: Equatable {
    case success
    case permissionDenied
    case saveFailed(String)
    case captureFailed(String)

    var title: String {
        switch self {
        case .success:
            return "Saved"
        case .permissionDenied:
            return "Permission Needed"
        case .saveFailed, .captureFailed:
            return "Capture Failed"
        }
    }

    var message: String {
        switch self {
        case .success:
            return "Your traced artwork has been saved to Photos."
        case .permissionDenied:
            return "Allow Photo Library Add access in Settings to save captures."
        case .saveFailed(let details):
            return "Could not save your image: \(details)"
        case .captureFailed(let details):
            return "Could not capture the current view: \(details)"
        }
    }
}
