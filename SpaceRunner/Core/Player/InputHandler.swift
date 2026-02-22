import UIKit
import SceneKit

// MARK: - Input Action

enum InputAction {
    case swipeLeft
    case swipeRight
    case swipeUp
    case swipeDown
    case tap
}

// MARK: - Input Handler Delegate

protocol InputHandlerDelegate: AnyObject {
    func didReceiveInput(_ action: InputAction)
}

// MARK: - Input Handler

/// Manages touch and swipe gesture recognition on an SCNView and
/// forwards parsed input actions to its delegate.
final class InputHandler {

    // MARK: - Properties

    weak var delegate: InputHandlerDelegate?
    private weak var view: SCNView?

    private var swipeLeftRecognizer: UISwipeGestureRecognizer?
    private var swipeRightRecognizer: UISwipeGestureRecognizer?
    private var swipeUpRecognizer: UISwipeGestureRecognizer?
    private var swipeDownRecognizer: UISwipeGestureRecognizer?
    private var tapRecognizer: UITapGestureRecognizer?

    private var isEnabled: Bool = true

    // MARK: - Setup

    /// Attaches swipe and tap gesture recognizers to the given SCNView.
    func setupGestures(on view: SCNView) {
        self.view = view

        // Remove any previously attached recognizers.
        removeGestures()

        // Swipe Left
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeLeft(_:)))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
        swipeLeftRecognizer = swipeLeft

        // Swipe Right
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeRight(_:)))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)
        swipeRightRecognizer = swipeRight

        // Swipe Up
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeUp(_:)))
        swipeUp.direction = .up
        view.addGestureRecognizer(swipeUp)
        swipeUpRecognizer = swipeUp

        // Swipe Down
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeDown(_:)))
        swipeDown.direction = .down
        view.addGestureRecognizer(swipeDown)
        swipeDownRecognizer = swipeDown

        // Tap
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.numberOfTapsRequired = 1
        view.addGestureRecognizer(tap)
        tapRecognizer = tap

        // Prevent the tap recognizer from firing when a swipe is recognized.
        if let swipeLeft = swipeLeftRecognizer {
            tap.require(toFail: swipeLeft)
        }
        if let swipeRight = swipeRightRecognizer {
            tap.require(toFail: swipeRight)
        }
        if let swipeUp = swipeUpRecognizer {
            tap.require(toFail: swipeUp)
        }
        if let swipeDown = swipeDownRecognizer {
            tap.require(toFail: swipeDown)
        }

        logDebug("Input gestures configured on SCNView.", category: .gameplay)
    }

    /// Enables or disables all gesture recognizers. Useful during countdown,
    /// game over screens, or pause states.
    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        swipeLeftRecognizer?.isEnabled = enabled
        swipeRightRecognizer?.isEnabled = enabled
        swipeUpRecognizer?.isEnabled = enabled
        swipeDownRecognizer?.isEnabled = enabled
        tapRecognizer?.isEnabled = enabled
    }

    // MARK: - Cleanup

    /// Removes all gesture recognizers from the view.
    func removeGestures() {
        guard let view = view else { return }

        if let recognizer = swipeLeftRecognizer {
            view.removeGestureRecognizer(recognizer)
            swipeLeftRecognizer = nil
        }
        if let recognizer = swipeRightRecognizer {
            view.removeGestureRecognizer(recognizer)
            swipeRightRecognizer = nil
        }
        if let recognizer = swipeUpRecognizer {
            view.removeGestureRecognizer(recognizer)
            swipeUpRecognizer = nil
        }
        if let recognizer = swipeDownRecognizer {
            view.removeGestureRecognizer(recognizer)
            swipeDownRecognizer = nil
        }
        if let recognizer = tapRecognizer {
            view.removeGestureRecognizer(recognizer)
            tapRecognizer = nil
        }
    }

    // MARK: - Gesture Handlers

    @objc private func handleSwipeLeft(_ gesture: UISwipeGestureRecognizer) {
        guard isEnabled, gesture.state == .ended else { return }
        delegate?.didReceiveInput(.swipeLeft)
    }

    @objc private func handleSwipeRight(_ gesture: UISwipeGestureRecognizer) {
        guard isEnabled, gesture.state == .ended else { return }
        delegate?.didReceiveInput(.swipeRight)
    }

    @objc private func handleSwipeUp(_ gesture: UISwipeGestureRecognizer) {
        guard isEnabled, gesture.state == .ended else { return }
        delegate?.didReceiveInput(.swipeUp)
    }

    @objc private func handleSwipeDown(_ gesture: UISwipeGestureRecognizer) {
        guard isEnabled, gesture.state == .ended else { return }
        delegate?.didReceiveInput(.swipeDown)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard isEnabled, gesture.state == .ended else { return }
        delegate?.didReceiveInput(.tap)
    }
}
