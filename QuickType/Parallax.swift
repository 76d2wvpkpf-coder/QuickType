import SwiftUI
#if os(iOS)
import CoreMotion
#endif

/// How far the phone is tilted, from -1 to 1 on each side. Layers move against it, by their own depth.
@Observable
final class Parallax {
    private(set) var tilt = CGSize.zero

    #if os(iOS)
    private let motion = CMMotionManager()
    #endif
    private var baseline: (roll: Double, pitch: Double)?
    /// Tilt, in radians, that counts as the full range.
    private static let range = 0.35

    #if os(macOS)
    /// Where the pointer is inside the window, and the window's size.
    var areaSize = CGSize.zero
    var pointer: CGPoint? {
        didSet {
            guard let pointer, areaSize.width > 0, areaSize.height > 0 else { tilt = .zero; return }
            let x = max(-1, min(1, (pointer.x / areaSize.width - 0.5) * 2))
            let y = max(-1, min(1, (pointer.y / areaSize.height - 0.5) * 2))
            // Softer than the pointer itself, so the layers glide.
            withAnimation(.smooth(duration: 0.5)) { tilt = CGSize(width: x, height: y) }
        }
    }

    func start() {}
    func stop() { tilt = .zero }
    #else
    func start() {
        stop()
        // Without sensors (the simulator) nothing moves.
        guard motion.isDeviceMotionAvailable else { return }
        motion.deviceMotionUpdateInterval = 1 / 30
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self, let attitude = data?.attitude else { return }
            self.update(roll: attitude.roll, pitch: attitude.pitch)
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        baseline = nil
        tilt = .zero
    }

    /// Only a change in how the phone is held moves the layers. Once the phone is still again,
    /// the baseline catches up and everything glides back to the middle.
    private func update(roll: Double, pitch: Double) {
        let base = baseline ?? (roll, pitch)
        baseline = (base.roll + (roll - base.roll) * 0.04, base.pitch + (pitch - base.pitch) * 0.04)

        let x = Self.shape((roll - base.roll) / Self.range)
        let y = Self.shape((pitch - base.pitch) / Self.range)
        // A small step each time, so the movement is soft.
        tilt = CGSize(width: tilt.width + (x - tilt.width) * 0.08, height: tilt.height + (y - tilt.height) * 0.08)
    }

    /// Ignores tiny tremors and keeps the result between -1 and 1.
    private static func shape(_ value: Double) -> Double {
        let dead = 0.04
        guard abs(value) > dead else { return 0 }
        let moved = value > 0 ? value - dead : value + dead
        return max(-1, min(1, moved))
    }
    #endif
}

private struct ParallaxKey: EnvironmentKey {
    static let defaultValue = Parallax()
}

extension EnvironmentValues {
    var parallax: Parallax {
        get { self[ParallaxKey.self] }
        set { self[ParallaxKey.self] = newValue }
    }
}

private struct ParallaxModifier: ViewModifier {
    let depth: CGFloat
    @Environment(\.parallax) private var parallax

    func body(content: Content) -> some View {
        content.offset(x: -parallax.tilt.width * depth, y: -parallax.tilt.height * depth)
    }
}

extension View {
    /// Moves the view against the tilt of the phone. A bigger depth moves further, so it looks closer.
    func parallax(_ depth: CGFloat) -> some View {
        modifier(ParallaxModifier(depth: depth))
    }
}
