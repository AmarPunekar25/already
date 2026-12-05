import AVFoundation
import UIKit
import Combine

@MainActor final class SessionPlayer: NSObject, ObservableObject {
    @Published var elapsed: TimeInterval = 0
    @Published var isPlaying = false
    @Published var error: String?
    let plan = SessionPlan()
    private let speech = AVSpeechSynthesizer()
    private var rain: AVAudioPlayer?
    private var timer: Timer?
    private var startedAt: Date?
    private var accumulated: TimeInterval = 0
    private var currentPhase = -1
    private var scene = ""
    var phase: Int { plan.phase(at: elapsed) }
    var remaining: String {
        let seconds = max(0, Int(ceil(plan.total - elapsed)))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(interrupted(_:)), name: AVAudioSession.interruptionNotification, object: nil)
    }
    func start(scene: String) {
        self.scene = scene
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            guard let url = Bundle.main.url(forResource: "Rain", withExtension: "wav") else { throw CocoaError(.fileNoSuchFile) }
            rain = try AVAudioPlayer(contentsOf: url)
            rain?.numberOfLoops = -1; rain?.volume = 0.38
            resume()
        } catch { self.error = "Audio could not start. End this session and try again." }
    }
    func toggle() { isPlaying ? pause() : resume() }
    func pause() {
        guard isPlaying else { return }
        update(); accumulated = elapsed; startedAt = nil; isPlaying = false
        timer?.invalidate(); timer = nil; rain?.pause(); speech.pauseSpeaking(at: .immediate)
        UIApplication.shared.isIdleTimerDisabled = false
    }
    private func resume() {
        guard phase < 4 else { return }
        do { try AVAudioSession.sharedInstance().setActive(true) }
        catch { self.error = "Audio could not resume. End this session and try again."; return }
        startedAt = Date(); isPlaying = true; rain?.play()
        if speech.isPaused { speech.continueSpeaking() }
        UIApplication.shared.isIdleTimerDisabled = true
        update()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.update() }
        }
    }
    private func update() {
        elapsed = min(plan.total, accumulated + (startedAt.map { Date().timeIntervalSince($0) } ?? 0))
        rain?.volume = 0.38 * plan.rainLevel(at: elapsed)
        if phase != currentPhase {
            currentPhase = phase; speech.stopSpeaking(at: .immediate)
            switch phase {
            case 0: speak("Let your eyes gently close. There is nothing to solve right now. Feel the bed or chair supporting you. Take a slow breath in, and let it go. Soften your jaw. Relax your shoulders. Let your arms and legs grow heavy. With every easy breath, allow yourself to become a little more comfortable. You can simply rest here.")
            case 1: speak("Now, enter this small moment as though it is happening to you. See through your own eyes. " + scene + " Let this moment feel natural. Gently repeat it in your imagination, with no effort. The rain will stay with you.")
            case 4: stop()
            default: break
            }
        }
    }
    private func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-IN") ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.40; utterance.volume = 0.85
        speech.speak(utterance)
    }
    func stop() {
        timer?.invalidate(); timer = nil; rain?.stop(); speech.stopSpeaking(at: .immediate)
        isPlaying = false; startedAt = nil
        UIApplication.shared.isIdleTimerDisabled = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    @objc private func interrupted(_ notification: Notification) {
        guard let value = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              AVAudioSession.InterruptionType(rawValue: value) == .began else { return }
        pause()
    }
}
