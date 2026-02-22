import AVFoundation

// MARK: - Waveform Type

enum Waveform {
    case sine
    case square
    case sawtooth
    case triangle
    case noise
}

// MARK: - ADSR Envelope

struct ADSREnvelope {
    /// Time in seconds to ramp from 0 to peak amplitude.
    let attack: Float
    /// Time in seconds to ramp from peak down to sustain level.
    let decay: Float
    /// Amplitude level during sustain phase (0...1).
    let sustainLevel: Float
    /// Time in seconds to ramp from sustain level to 0.
    let release: Float

    static let quick = ADSREnvelope(attack: 0.005, decay: 0.02, sustainLevel: 0.6, release: 0.05)
    static let short = ADSREnvelope(attack: 0.01, decay: 0.05, sustainLevel: 0.5, release: 0.1)
    static let medium = ADSREnvelope(attack: 0.02, decay: 0.1, sustainLevel: 0.7, release: 0.15)
    static let long = ADSREnvelope(attack: 0.05, decay: 0.2, sustainLevel: 0.6, release: 0.3)
    static let pad = ADSREnvelope(attack: 0.1, decay: 0.3, sustainLevel: 0.5, release: 0.4)
    static let percussive = ADSREnvelope(attack: 0.001, decay: 0.05, sustainLevel: 0.0, release: 0.05)
    static let noiseBurst = ADSREnvelope(attack: 0.001, decay: 0.02, sustainLevel: 0.0, release: 0.02)
}

// MARK: - Sound Synthesizer

final class SoundSynthesizer {

    // MARK: - Constants

    static let defaultSampleRate: Double = 44100

    // MARK: - Core Synthesis

    /// Generates a PCM buffer containing a synthesized tone.
    ///
    /// - Parameters:
    ///   - frequency: Fundamental frequency in Hz.
    ///   - duration: Total duration in seconds.
    ///   - waveform: The type of waveform to generate.
    ///   - envelope: ADSR envelope controlling amplitude over time.
    ///   - sampleRate: Samples per second.
    /// - Returns: A mono Float32 `AVAudioPCMBuffer`, or nil on failure.
    static func synthesize(
        frequency: Float,
        duration: Float,
        waveform: Waveform,
        envelope: ADSREnvelope,
        sampleRate: Double = defaultSampleRate
    ) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(Double(duration) * sampleRate)
        guard frameCount > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return nil }

        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        let totalSamples = Int(frameCount)

        for i in 0..<totalSamples {
            let time = Float(i) / Float(sampleRate)
            let sample = waveformSample(waveform: waveform, frequency: frequency, time: time)
            let amp = envelopeAmplitude(envelope: envelope, time: time, duration: duration)
            channelData[i] = sample * amp
        }

        return buffer
    }

    /// Generates a PCM buffer with a frequency sweep (glide from startFreq to endFreq).
    static func synthesizeSweep(
        startFreq: Float,
        endFreq: Float,
        duration: Float,
        waveform: Waveform,
        envelope: ADSREnvelope,
        sampleRate: Double = defaultSampleRate
    ) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(Double(duration) * sampleRate)
        guard frameCount > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return nil }

        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        let totalSamples = Int(frameCount)
        var phase: Float = 0

        for i in 0..<totalSamples {
            let time = Float(i) / Float(sampleRate)
            let t = time / duration // normalized 0...1
            let freq = startFreq + (endFreq - startFreq) * t
            let sample = waveformSampleFromPhase(waveform: waveform, phase: phase)
            let amp = envelopeAmplitude(envelope: envelope, time: time, duration: duration)
            channelData[i] = sample * amp

            // Advance phase based on current frequency.
            phase += freq / Float(sampleRate)
            if phase >= 1.0 { phase -= 1.0 }
        }

        return buffer
    }

    /// Mixes multiple buffers into one by summing and normalizing.
    /// All input buffers should share the same format. Output length equals
    /// the longest input buffer.
    static func mixBuffers(_ buffers: [AVAudioPCMBuffer]) -> AVAudioPCMBuffer? {
        guard !buffers.isEmpty else { return nil }

        let sampleRate = buffers[0].format.sampleRate
        let maxLength = buffers.map { $0.frameLength }.max() ?? 0
        guard maxLength > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: maxLength)
        else { return nil }

        output.frameLength = maxLength
        guard let outData = output.floatChannelData?[0] else { return nil }

        // Zero out.
        for i in 0..<Int(maxLength) {
            outData[i] = 0
        }

        // Sum all buffers.
        for buffer in buffers {
            guard let srcData = buffer.floatChannelData?[0] else { continue }
            let count = Int(buffer.frameLength)
            for i in 0..<count {
                outData[i] += srcData[i]
            }
        }

        // Normalize if any sample exceeds [-1, 1].
        var peak: Float = 0
        for i in 0..<Int(maxLength) {
            let absVal = abs(outData[i])
            if absVal > peak { peak = absVal }
        }
        if peak > 1.0 {
            let scale = 1.0 / peak
            for i in 0..<Int(maxLength) {
                outData[i] *= scale
            }
        }

        return output
    }

    // MARK: - Waveform Helpers

    private static func waveformSample(
        waveform: Waveform,
        frequency: Float,
        time: Float
    ) -> Float {
        let phase = (time * frequency).truncatingRemainder(dividingBy: 1.0)
        return waveformSampleFromPhase(waveform: waveform, phase: phase)
    }

    private static func waveformSampleFromPhase(
        waveform: Waveform,
        phase: Float
    ) -> Float {
        switch waveform {
        case .sine:
            return sinf(phase * 2 * .pi)

        case .square:
            return phase < 0.5 ? 1.0 : -1.0

        case .sawtooth:
            return 2.0 * phase - 1.0

        case .triangle:
            if phase < 0.25 {
                return 4.0 * phase
            } else if phase < 0.75 {
                return 2.0 - 4.0 * phase
            } else {
                return -4.0 + 4.0 * phase
            }

        case .noise:
            return Float.random(in: -1.0...1.0)
        }
    }

    // MARK: - Envelope Helper

    private static func envelopeAmplitude(
        envelope: ADSREnvelope,
        time: Float,
        duration: Float
    ) -> Float {
        let a = envelope.attack
        let d = envelope.decay
        let s = envelope.sustainLevel
        let r = envelope.release

        let releaseStart = max(duration - r, a + d)

        if time < a {
            // Attack phase: ramp 0 -> 1.
            return a > 0 ? time / a : 1.0
        } else if time < a + d {
            // Decay phase: ramp 1 -> sustainLevel.
            let decayProgress = (time - a) / d
            return 1.0 - (1.0 - s) * decayProgress
        } else if time < releaseStart {
            // Sustain phase.
            return s
        } else if time < duration {
            // Release phase: ramp sustainLevel -> 0.
            let releaseProgress = (time - releaseStart) / r
            return s * (1.0 - releaseProgress)
        }
        return 0
    }

    // MARK: - Pre-built Sound Effects

    /// Short bright chime: ascending two-note (C5, E5), sine wave, quick attack/release.
    static func coinCollectSound() -> AVAudioPCMBuffer? {
        let c5: Float = 523.25
        let e5: Float = 659.25
        let noteDuration: Float = 0.08
        let env = ADSREnvelope(attack: 0.005, decay: 0.02, sustainLevel: 0.5, release: 0.04)

        guard let note1 = synthesize(frequency: c5, duration: noteDuration, waveform: .sine, envelope: env),
              let note2 = synthesize(frequency: e5, duration: noteDuration, waveform: .sine, envelope: env)
        else { return nil }

        return concatenateBuffers([note1, note2])
    }

    /// Sparkly three-note arpeggio (C5, E5, G5), triangle wave.
    static func gemCollectSound() -> AVAudioPCMBuffer? {
        let c5: Float = 523.25
        let e5: Float = 659.25
        let g5: Float = 783.99
        let noteDuration: Float = 0.07
        let env = ADSREnvelope(attack: 0.005, decay: 0.02, sustainLevel: 0.5, release: 0.04)

        guard let note1 = synthesize(frequency: c5, duration: noteDuration, waveform: .triangle, envelope: env),
              let note2 = synthesize(frequency: e5, duration: noteDuration, waveform: .triangle, envelope: env),
              let note3 = synthesize(frequency: g5, duration: noteDuration, waveform: .triangle, envelope: env)
        else { return nil }

        return concatenateBuffers([note1, note2, note3])
    }

    /// Quick upward frequency sweep (200Hz -> 800Hz), 0.15s, square wave.
    static func jumpSound() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.005, decay: 0.03, sustainLevel: 0.6, release: 0.05)
        return synthesizeSweep(
            startFreq: 200, endFreq: 800,
            duration: 0.15, waveform: .square, envelope: env
        )
    }

    /// Quick downward sweep (600Hz -> 200Hz), 0.2s, sawtooth wave.
    static func slideSound() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.005, decay: 0.04, sustainLevel: 0.5, release: 0.08)
        return synthesizeSweep(
            startFreq: 600, endFreq: 200,
            duration: 0.2, waveform: .sawtooth, envelope: env
        )
    }

    /// Low rumble descending (300Hz -> 50Hz), 0.5s, mixed noise + square, slow release.
    static func deathSound() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.01, decay: 0.1, sustainLevel: 0.7, release: 0.25)
        guard let sweep = synthesizeSweep(
            startFreq: 300, endFreq: 50,
            duration: 0.5, waveform: .square, envelope: env
        ) else { return nil }

        let noiseEnv = ADSREnvelope(attack: 0.01, decay: 0.15, sustainLevel: 0.3, release: 0.2)
        guard let noise = synthesize(
            frequency: 100, duration: 0.5,
            waveform: .noise, envelope: noiseEnv
        ) else { return nil }

        // Scale noise down before mixing.
        scaleBuffer(noise, gain: 0.4)
        return mixBuffers([sweep, noise])
    }

    /// Ascending arpeggio with long sustain, bright sine.
    static func powerUpSound() -> AVAudioPCMBuffer? {
        let freqs: [Float] = [261.63, 329.63, 392.0, 523.25, 659.25] // C4, E4, G4, C5, E5
        let noteDuration: Float = 0.1
        let env = ADSREnvelope(attack: 0.01, decay: 0.02, sustainLevel: 0.7, release: 0.05)
        let lastEnv = ADSREnvelope(attack: 0.01, decay: 0.05, sustainLevel: 0.6, release: 0.2)

        var notes: [AVAudioPCMBuffer] = []
        for (index, freq) in freqs.enumerated() {
            let e = (index == freqs.count - 1) ? lastEnv : env
            let dur = (index == freqs.count - 1) ? noteDuration * 2 : noteDuration
            guard let note = synthesize(frequency: freq, duration: dur, waveform: .sine, envelope: e)
            else { return nil }
            notes.append(note)
        }

        return concatenateBuffers(notes)
    }

    /// Metallic clang: noise burst + high sine ping.
    static func shieldHitSound() -> AVAudioPCMBuffer? {
        let noiseEnv = ADSREnvelope(attack: 0.001, decay: 0.03, sustainLevel: 0.0, release: 0.02)
        guard let noiseBurst = synthesize(
            frequency: 1000, duration: 0.08,
            waveform: .noise, envelope: noiseEnv
        ) else { return nil }

        let pingEnv = ADSREnvelope(attack: 0.001, decay: 0.05, sustainLevel: 0.3, release: 0.1)
        guard let ping = synthesize(
            frequency: 2200, duration: 0.15,
            waveform: .sine, envelope: pingEnv
        ) else { return nil }

        scaleBuffer(noiseBurst, gain: 0.6)
        return mixBuffers([noiseBurst, ping])
    }

    /// Short sine beep at 880Hz, 0.1s.
    static func countdownBeep() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.005, decay: 0.02, sustainLevel: 0.6, release: 0.03)
        return synthesize(frequency: 880, duration: 0.1, waveform: .sine, envelope: env)
    }

    /// Longer sine at 1760Hz, 0.3s.
    static func countdownGo() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.005, decay: 0.05, sustainLevel: 0.7, release: 0.1)
        return synthesize(frequency: 1760, duration: 0.3, waveform: .sine, envelope: env)
    }

    /// Quick click: very short noise burst.
    static func menuSelectSound() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.001, decay: 0.01, sustainLevel: 0.0, release: 0.01)
        return synthesize(frequency: 1000, duration: 0.03, waveform: .noise, envelope: env)
    }

    /// Cash register style: two quick notes.
    static func purchaseSound() -> AVAudioPCMBuffer? {
        let env = ADSREnvelope(attack: 0.003, decay: 0.03, sustainLevel: 0.4, release: 0.04)
        guard let note1 = synthesize(frequency: 1318.5, duration: 0.08, waveform: .sine, envelope: env),
              let note2 = synthesize(frequency: 1760.0, duration: 0.12, waveform: .sine, envelope: env)
        else { return nil }

        // Add a tiny noise click on top of the first note for register feel.
        let clickEnv = ADSREnvelope.noiseBurst
        guard let click = synthesize(frequency: 800, duration: 0.03, waveform: .noise, envelope: clickEnv)
        else { return nil }

        scaleBuffer(click, gain: 0.3)
        guard let firstBeat = mixBuffers([note1, click]) else { return nil }

        return concatenateBuffers([firstBeat, note2])
    }

    // MARK: - Buffer Utilities

    /// Concatenates an array of buffers sequentially into one.
    static func concatenateBuffers(_ buffers: [AVAudioPCMBuffer]) -> AVAudioPCMBuffer? {
        guard !buffers.isEmpty else { return nil }

        let sampleRate = buffers[0].format.sampleRate
        let totalFrames = buffers.reduce(AVAudioFrameCount(0)) { $0 + $1.frameLength }
        guard totalFrames > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames)
        else { return nil }

        output.frameLength = totalFrames
        guard let outData = output.floatChannelData?[0] else { return nil }

        var offset = 0
        for buffer in buffers {
            guard let srcData = buffer.floatChannelData?[0] else { continue }
            let count = Int(buffer.frameLength)
            for i in 0..<count {
                outData[offset + i] = srcData[i]
            }
            offset += count
        }

        return output
    }

    /// Scales every sample in a buffer by a gain factor (in place).
    static func scaleBuffer(_ buffer: AVAudioPCMBuffer, gain: Float) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let count = Int(buffer.frameLength)
        for i in 0..<count {
            data[i] *= gain
        }
    }
}
