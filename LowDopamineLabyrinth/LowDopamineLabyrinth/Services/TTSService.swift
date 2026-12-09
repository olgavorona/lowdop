import AVFoundation

@MainActor
class TTSService: NSObject, ObservableObject {
    private var audioPlayer: AVAudioPlayer?
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var language: AppLanguage = .english
    private var onFinished: (() -> Void)?
    private let makeAudioPlayer: (URL) throws -> AVAudioPlayer

    init(makeAudioPlayer: @escaping (URL) throws -> AVAudioPlayer = { try AVAudioPlayer(contentsOf: $0) }) {
        self.makeAudioPlayer = makeAudioPlayer
        super.init()
    }

    /// Narration audio only exists in English for some content (e.g. the
    /// completion question), so callers gate those extras on this flag.
    var isEnglish: Bool { language == .english }

    func setLanguage(_ language: AppLanguage) {
        self.language = language
    }

    @discardableResult
    func playAudio(_ filename: String?, localizedText: String? = nil, then next: (() -> Void)? = nil) -> Bool {
        guard let filename = filename, !filename.isEmpty else { return false }

        let name = (filename as NSString).deletingPathExtension
        let ext = (filename as NSString).pathExtension

        if language != .english,
           let localizedURL = LanguageAudioPackManager.shared.audioURL(for: filename, language: language) {
            if playURL(localizedURL, then: next) { return true }
        }
        if language != .english,
           language.audioPackID == nil,
           let localizedText = localizedText?.trimmingCharacters(in: .whitespacesAndNewlines),
           !localizedText.isEmpty {
            return speak(localizedText)
        }
        if playBundledAudio(named: name, ext: ext, subdirectory: "audio", then: next) { return true }

        guard filename == "onboarding_trace_intro.mp3" else { return false }
        let instruction = LabyrinthLoader.shared.localizedNarration(
            "Draw the path with your finger or Apple Pencil. Start at the green go marker."
        )
        return speak(instruction)
    }

    @discardableResult
    func playBundledAudio(named name: String, ext: String = "mp3", subdirectory: String? = "audio", then next: (() -> Void)? = nil) -> Bool {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext, subdirectory: subdirectory) else {
            return false
        }
        return playURL(url, then: next)
    }

    func prepareAudio(for labyrinth: Labyrinth) {
        // Narration uses the selected language pack when it is downloaded,
        // with the bundled English track as the offline fallback.
    }

    func stop() {
        onFinished = nil
        audioPlayer?.delegate = nil
        audioPlayer?.stop()
        audioPlayer = nil
        speechSynthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - Private

    private func playURL(_ url: URL, then next: (() -> Void)? = nil) -> Bool {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            let player = try makeAudioPlayer(url)
            stop()
            audioPlayer = player
            onFinished = next
            player.delegate = self
            guard player.play() else {
                stop()
                return false
            }
            return true
        } catch {
            print("[TTSService] Failed to play \(url.lastPathComponent): \(error)")
            return false
        }
    }

    private func speak(_ text: String) -> Bool {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("[TTSService] Could not activate audio session for speech: \(error)")
            return false
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language.speechLanguageIdentifier)
        speechSynthesizer.speak(utterance)
        return true
    }
}

extension TTSService: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            // A stopped or replaced player may already have queued its delegate call.
            guard self.audioPlayer === player else { return }
            let callback = self.onFinished
            self.onFinished = nil
            if flag { callback?() }
        }
    }
}
