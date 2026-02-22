import AVFoundation

/// Shared utilities for procedural music generation: ADSR envelopes,
/// buffer normalization, and audio effects.
enum MusicUtilities {

    // MARK: - ADSR Envelope

    /// Calculates amplitude at a given time using ADSR envelope parameters.
    static func envelopeAmp(
        _ env: ADSREnvelope,
        time: Float,
        duration: Float
    ) -> Float {
        let a = env.attack
        let d = env.decay
        let s = env.sustainLevel
        let r = env.release
        let releaseStart = max(duration - r, a + d)

        if time < a {
            return a > 0 ? time / a : 1.0
        } else if time < a + d {
            let progress = (time - a) / d
            return 1.0 - (1.0 - s) * progress
        } else if time < releaseStart {
            return s
        } else if time < duration {
            let progress = (time - releaseStart) / r
            return s * (1.0 - progress)
        }
        return 0
    }

    // MARK: - Buffer Helpers

    /// Creates an empty mono Float32 buffer at the music sample rate.
    static func makeBuffer(frameCount: AVAudioFrameCount) -> AVAudioPCMBuffer? {
        guard frameCount > 0,
              let format = AVAudioFormat(
                  standardFormatWithSampleRate: MusicGenerator.sampleRate, channels: 1
              ),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return nil }

        buffer.frameLength = frameCount
        guard let data = buffer.floatChannelData?[0] else { return nil }
        for i in 0..<Int(frameCount) { data[i] = 0 }
        return buffer
    }

    /// Normalizes a buffer so peak amplitude is 0.95.
    static func normalizeBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let count = Int(buffer.frameLength)

        var peak: Float = 0
        for i in 0..<count {
            let absVal = abs(data[i])
            if absVal > peak { peak = absVal }
        }

        guard peak > 0 else { return }
        let scale: Float = 0.95 / peak
        for i in 0..<count {
            data[i] *= scale
        }
    }

    // MARK: - Effects

    /// Applies a simple single-tap delay/echo effect to the buffer in place.
    static func applyDelayEffect(
        _ buffer: AVAudioPCMBuffer,
        delaySeconds: Double,
        feedback: Float,
        mix: Float
    ) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        let delaySamples = Int(delaySeconds * MusicGenerator.sampleRate)
        guard delaySamples > 0, delaySamples < frameCount else { return }

        // Work on a copy to avoid feedback reading from already-modified data.
        var delayed = [Float](repeating: 0, count: frameCount)
        for i in 0..<frameCount {
            delayed[i] = data[i]
        }

        for i in delaySamples..<frameCount {
            delayed[i] += delayed[i - delaySamples] * feedback
        }

        let dry = 1.0 - mix
        for i in 0..<frameCount {
            data[i] = data[i] * dry + delayed[i] * mix
        }
    }
}
