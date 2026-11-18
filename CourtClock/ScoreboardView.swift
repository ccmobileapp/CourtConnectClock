import UIKit

final class ScoreboardView: UIView {
    private static let digits = [
        "abcdef", "bc", "abdeg", "abcdg", "bcfg",
        "acdfg", "acdefg", "abc", "abcdefg", "abcdfg"
    ]

    var seconds = 0 {
        didSet {
            guard seconds != oldValue else { return }
            accessibilityValue = "\(seconds / 60) minutes, \(seconds % 60) seconds"
            setNeedsDisplay()
        }
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let scale = min(bounds.width / 392, bounds.height / 124)
        guard scale > 0 else { return }
        context.translateBy(x: (bounds.width - 392 * scale) / 2,
                            y: (bounds.height - 124 * scale) / 2)
        context.scaleBy(x: scale, y: scale)

        let lit = UIColor(red: 1, green: 0.33, blue: 0.23, alpha: 1)
        let unlit = UIColor(red: 0.19, green: 0.095, blue: 0.10, alpha: 1)
        let segments = [
            CGRect(x: 12, y: 0, width: 56, height: 12),
            CGRect(x: 68, y: 12, width: 12, height: 43),
            CGRect(x: 68, y: 69, width: 12, height: 43),
            CGRect(x: 12, y: 112, width: 56, height: 12),
            CGRect(x: 0, y: 69, width: 12, height: 43),
            CGRect(x: 0, y: 12, width: 12, height: 43),
            CGRect(x: 12, y: 56, width: 56, height: 12)
        ]
        let minutes = seconds / 60
        let values = [minutes / 10, minutes % 10, (seconds % 60) / 10, seconds % 10]
        let offsets: [CGFloat] = [0, 94, 218, 312]
        for (value, offset) in zip(values, offsets) {
            let activeSegments = Self.digits[value]
            for (segment, frame) in zip("abcdefg", segments) {
                context.setFillColor((activeSegments.contains(segment) ? lit : unlit).cgColor)
                context.fill(frame.offsetBy(dx: offset, dy: 0))
            }
        }

        context.setFillColor(lit.cgColor)
        context.fill(CGRect(x: 190, y: 38, width: 12, height: 12))
        context.fill(CGRect(x: 190, y: 74, width: 12, height: 12))
    }
}
