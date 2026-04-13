import Foundation
import WatchConnectivity

class WatchConnectivityService: NSObject, ObservableObject, WCSessionDelegate {
    @Published var isWatchReachable: Bool = false
    @Published var watchSteps: Int? = nil

    // Callback invoked when watch requests a fresh phrase
    var onPhraseRequested: (() -> Void)?

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: - Sending to Watch

    func sendStepUpdate(steps: Int, mood: CompanionMood, phrase: String, goal: Int) {
        let message: [String: Any] = [
            WatchMessageKey.messageType: WatchMessageType.stepUpdate.rawValue,
            WatchMessageKey.steps:       steps,
            WatchMessageKey.mood:        mood.rawValue,
            WatchMessageKey.phrase:      phrase,
            WatchMessageKey.goal:        goal,
            WatchMessageKey.timestamp:   Date().timeIntervalSince1970
        ]
        sendToWatch(message)
    }

    func sendPhraseUpdate(phrase: String) {
        let message: [String: Any] = [
            WatchMessageKey.messageType: WatchMessageType.phraseUpdate.rawValue,
            WatchMessageKey.phrase:      phrase,
            WatchMessageKey.timestamp:   Date().timeIntervalSince1970
        ]
        sendToWatch(message)
    }

    private func sendToWatch(_ message: [String: Any]) {
        guard WCSession.default.activationState == .activated else { return }
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message, replyHandler: nil, errorHandler: { error in
                // Fall back to transferUserInfo on send failure
                WCSession.default.transferUserInfo(message)
            })
        } else {
            WCSession.default.transferUserInfo(message)
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleIncoming(message)
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        handleIncoming(userInfo)
    }

    private func handleIncoming(_ message: [String: Any]) {
        guard
            let typeRaw = message[WatchMessageKey.messageType] as? String,
            let type = WatchMessageType(rawValue: typeRaw)
        else { return }

        DispatchQueue.main.async {
            switch type {
            case .watchSteps:
                self.watchSteps = message[WatchMessageKey.steps] as? Int
            case .phraseRequest:
                self.onPhraseRequested?()
            default:
                break
            }
        }
    }

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        DispatchQueue.main.async {
            self.isWatchReachable = activationState == .activated
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchReachable = session.isReachable
        }
    }
}
