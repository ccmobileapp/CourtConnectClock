import Foundation

struct Countdown {
    enum Status: Equatable { case ready, running, paused, finished }

    private(set) var status: Status = .ready
    private(set) var remaining: TimeInterval
    private var deadline: TimeInterval?

    init(minutes: Int) {
        remaining = TimeInterval(minutes * 60)
    }

    var seconds: Int { Int(ceil(remaining)) }

    mutating func reset(minutes: Int) {
        self = Countdown(minutes: minutes)
    }

    mutating func start(at now: TimeInterval) {
        guard status == .ready || status == .paused else { return }
        deadline = now + remaining
        status = .running
    }

    // Returns true exactly once when a run reaches zero.
    mutating func advance(to now: TimeInterval) -> Bool {
        guard let deadline = deadline else { return false }
        remaining = max(0, deadline - now)
        guard remaining == 0 else { return false }
        self.deadline = nil
        status = .finished
        return true
    }

    mutating func pause(at now: TimeInterval) -> Bool {
        guard status == .running else { return false }
        if advance(to: now) { return true }
        deadline = nil
        status = .paused
        return false
    }
}
