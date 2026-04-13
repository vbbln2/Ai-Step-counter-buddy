import Foundation
import WatchConnectivity

class WatchConnectivityService: NSObject, ObservableObject, WCSessionDelegate {
    @Published var steps: Int = 0
    @Published var mood: CompanionMood = .okay
    @Published var phrase: String = "Waiting for your phone..."
    @Published var goal: Int = 10000
    @Published var isPhoneReachable: Bool = false

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: - Request new phrase from phone

    func requestPhrase() {
        let message: [String: Any] = [
            WatchMessageKey.messageType: WatchMessageType.phraseRequest.rawValue,
            WatchMessageKey.timestamp: Date().timeIntervalSince1970
        ]
        guard WCSession.default.activationState == .activated else { return }
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message, replyHandler: nil, errorHandler: nil)
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleMessage(message)
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        handleMessage(userInfo)
    }

    private func handleMessage(_ message: [String: Any]) {
        guard
            let typeRaw = message[WatchMessageKey.messageType] as? String,
            let type = WatchMessageType(rawValue: typeRaw)
        else { return }

        DispatchQueue.main.async {
            switch type {
            case .stepUpdate:
                if let s = message[WatchMessageKey.steps] as? Int { self.steps = s }
                if let moodRaw = message[WatchMessageKey.mood] as? String,
                   let m = CompanionMood(rawValue: moodRaw) { self.mood = m }
                if let p = message[WatchMessageKey.phrase] as? String { self.phrase = p }
                if let g = message[WatchMessageKey.goal] as? Int { self.goal = g }

            case .phraseUpdate:
                if let p = message[WatchMessageKey.phrase] as? String { self.phrase = p }

            default:
                break
            }
        }
    }

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        DispatchQueue.main.async {
            self.isPhoneReachable = activationState == .activated
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isPhoneReachable = session.isReachable
        }
    }
}
