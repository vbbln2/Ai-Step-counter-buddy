// Compiled into BOTH the iOS and watchOS targets.
// Defines the WatchConnectivity message protocol between phone and watch.

enum WatchMessageKey {
    static let messageType = "msgType"
    static let steps       = "steps"
    static let mood        = "mood"
    static let goal        = "goal"
    static let phrase      = "phrase"
    static let timestamp   = "ts"
}

enum WatchMessageType: String {
    case stepUpdate    = "stepUpdate"    // Phone -> Watch: current steps + mood + phrase + goal
    case phraseUpdate  = "phraseUpdate"  // Phone -> Watch: new Claude-generated phrase
    case phraseRequest = "phraseReq"     // Watch -> Phone: user wants a new phrase
    case watchSteps    = "watchSteps"    // Watch -> Phone: watch-sourced step count (future use)
}
