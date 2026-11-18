import AVFoundation
import UIKit

final class ClockViewController: UIViewController {
    private static let durationKey = "periodMinutes"
    private let board = ScoreboardView()
    private let statusLabel = UILabel()
    private let durationButton = UIButton(type: .system)
    private let startButton = UIButton(type: .system)
    private let resetButton = UIButton(type: .system)
    private let testButton = UIButton(type: .system)
    private let buzzer = Buzzer()
    private weak var saveDurationAction: UIAlertAction?
    private var timer: Timer?
    private var minutes = 10
    private var clock = Countdown(minutes: 10)

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    override func viewDidLoad() {
        super.viewDidLoad()
        let storedMinutes = UserDefaults.standard.integer(forKey: Self.durationKey)
        if (1...99).contains(storedMinutes) { minutes = storedMinutes }
        clock.reset(minutes: minutes)
        buildInterface()
        render()
    }

    func pauseForBackground() {
        guard isViewLoaded, clock.status == .running else { return }
        // Freeze at the time the app leaves the foreground. An already elapsed
        // period is marked final without starting audio in the background.
        _ = clock.pause(at: ProcessInfo.processInfo.systemUptime)
        render()
    }

    private func buildInterface() {
        view.backgroundColor = UIColor(white: 0.055, alpha: 1)

        let title = UILabel()
        title.text = "CourtClock"
        title.font = .systemFont(ofSize: 25, weight: .heavy)
        title.textColor = .white
        title.accessibilityTraits = .header

        statusLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        statusLabel.textColor = UIColor(white: 0.74, alpha: 1)
        statusLabel.textAlignment = .center

        let header = UIStackView(arrangedSubviews: [title, UIView(), durationButton])
        header.alignment = .center

        style(durationButton, title: "", action: #selector(editDuration))
        style(startButton, title: "Start", action: #selector(toggleClock))
        style(resetButton, title: "Reset", action: #selector(resetClock))
        style(testButton, title: "Test Buzzer", action: #selector(testBuzzer))

        startButton.backgroundColor = UIColor(red: 1, green: 0.33, blue: 0.23, alpha: 1)
        startButton.setTitleColor(.black, for: .normal)
        startButton.setTitleColor(UIColor(white: 0.32, alpha: 1), for: .disabled)

        board.isAccessibilityElement = true
        board.accessibilityLabel = "Time remaining"
        board.contentMode = .redraw
        board.isOpaque = false

        let controls = UIStackView(arrangedSubviews: [startButton, resetButton, testButton])
        controls.distribution = .fillEqually
        controls.spacing = 12

        let layout = UIStackView(arrangedSubviews: [header, statusLabel, board, controls])
        layout.axis = .vertical
        layout.spacing = 16
        layout.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(layout)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            layout.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 28),
            layout.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -28),
            layout.topAnchor.constraint(equalTo: safe.topAnchor, constant: 20),
            layout.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -24),
            header.heightAnchor.constraint(equalToConstant: 48),
            statusLabel.heightAnchor.constraint(equalToConstant: 24),
            controls.heightAnchor.constraint(equalToConstant: 68)
        ])
    }

    private func style(_ button: UIButton, title: String, action: Selector) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(UIColor(white: 0.57, alpha: 1), for: .disabled)
        button.backgroundColor = UIColor(white: 0.16, alpha: 1)
        button.layer.cornerRadius = 10
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .bold)
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 14, bottom: 8, right: 14)
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    private func render() {
        let running = clock.status == .running
        UIApplication.shared.isIdleTimerDisabled = running
        if !running {
            timer?.invalidate()
            timer = nil
        }
        board.seconds = clock.seconds
        durationButton.setTitle("Period length · \(minutes) min", for: .normal)
        durationButton.isEnabled = !running
        startButton.isEnabled = clock.status != .finished

        switch clock.status {
        case .ready:
            statusLabel.text = "Ready"
            startButton.setTitle("Start", for: .normal)
        case .running:
            statusLabel.text = "Running"
            startButton.setTitle("Pause", for: .normal)
        case .paused:
            statusLabel.text = "Paused"
            startButton.setTitle("Resume", for: .normal)
        case .finished:
            statusLabel.text = "End of period"
            startButton.setTitle("Start", for: .normal)
        }
    }

    @objc private func toggleClock() {
        let now = ProcessInfo.processInfo.systemUptime
        if clock.status == .running {
            let finished = clock.pause(at: now)
            render()
            if finished { signalEnd() }
            return
        }
        clock.start(at: now)
        guard clock.status == .running else { return }
        buzzer.prepare()
        let timer = Timer(timeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.tick()
        }
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
        tick()
    }

    private func tick() {
        let finished = clock.advance(to: ProcessInfo.processInfo.systemUptime)
        if finished {
            render()
            signalEnd()
        } else {
            board.seconds = clock.seconds
        }
    }

    private func signalEnd() {
        playBuzzer()
        UIAccessibility.post(notification: .announcement, argument: "End of period")
    }

    @objc private func resetClock() {
        buzzer.stop()
        clock.reset(minutes: minutes)
        render()
    }

    @objc private func testBuzzer() { playBuzzer() }

    private func playBuzzer() {
        guard !buzzer.play() else { return }
        let alert = UIAlertController(title: "Buzzer unavailable",
                                      message: "Check that BuzzerSDSP01.wav is bundled and the audio output is available.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func editDuration() {
        let alert = UIAlertController(title: "Period length",
                                      message: "Enter 1 to 99 minutes. Saving resets the clock.",
                                      preferredStyle: .alert)
        alert.addTextField { [minutes] field in
            field.keyboardType = .numberPad
            field.text = String(minutes)
            field.clearButtonMode = .whileEditing
            field.accessibilityLabel = "Minutes"
            field.addTarget(self, action: #selector(self.validateDuration(_:)), for: .editingChanged)
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        let save = UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard let self = self,
                  let input = alert?.textFields?.first?.text,
                  let value = Int(input), (1...99).contains(value) else { return }
            self.minutes = value
            UserDefaults.standard.set(value, forKey: Self.durationKey)
            self.resetClock()
        }
        saveDurationAction = save
        alert.addAction(save)
        present(alert, animated: true)
    }
    @objc private func validateDuration(_ field: UITextField) {
        let minutes = Int(field.text ?? "") ?? 0
        saveDurationAction?.isEnabled = (1...99).contains(minutes)
    }
}

private final class Buzzer {
    private let player: AVAudioPlayer?

    init() {
        player = Bundle.main.url(forResource: "BuzzerSDSP01", withExtension: "wav")
            .flatMap { try? AVAudioPlayer(contentsOf: $0) }
    }

    func prepare() {
        guard let player = player, !player.isPlaying else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        player.prepareToPlay()
    }

    func play() -> Bool {
        guard let player = player else { return false }
        prepare()
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setActive(true)
            player.currentTime = 0
            return player.play()
        } catch {
            return false
        }
    }

    func stop() {
        player?.stop()
        player?.currentTime = 0
    }
}
