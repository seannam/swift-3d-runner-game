import AVFoundation

/// Generates procedural background music buffers using layered waveform synthesis.
/// All output is mono Float32 at 44100 Hz, designed to loop seamlessly.
final class MusicGenerator {

    // MARK: - Constants

    static let sampleRate: Double = 44100

    // MARK: - Note Frequencies (Hz)

    // Octave 2
    static let c2:  Float = 65.41
    static let eb2: Float = 77.78
    static let g2:  Float = 98.00
    static let ab2: Float = 103.83
    static let bb2: Float = 116.54

    // Octave 3
    static let c3:  Float = 130.81
    static let eb3: Float = 155.56
    static let g3:  Float = 196.00
    static let ab3: Float = 207.65
    static let bb3: Float = 233.08

    // Octave 4
    static let c4:  Float = 261.63
    static let eb4: Float = 311.13
    static let g4:  Float = 392.00
    static let ab4: Float = 415.30
    static let bb4: Float = 466.16

    // Octave 5
    static let c5:  Float = 523.25
    static let eb5: Float = 622.25
    static let g5:  Float = 783.99

    // MARK: - Chord / Progression Definitions

    /// Progression: Cm - Ab - Eb - Bb (dark sci-fi feel).
    static let chordProgression: [[Float]] = [
        [c3, eb3, g3],     // Cm
        [ab2, c3, eb3],    // Ab
        [eb3, g3, bb3],    // Eb
        [bb2, eb3, g3]     // Bb
    ]

    /// Root notes for the bass line (one per chord).
    static let bassRoots: [Float] = [c2, ab2, eb2, bb2]

    /// Arpeggio note pools per chord (spanning octave 4-5 for brightness).
    static let arpeggioNotes: [[Float]] = [
        [c4, eb4, g4, c5],
        [ab3, c4, eb4, ab4],
        [eb4, g4, bb4, eb5],
        [bb3, eb4, g4, bb4]
    ]

    // MARK: - Gameplay Music

    /// Generates an energetic, loopable gameplay music buffer.
    static func generateGameplayMusic(
        bpm: Float = 128,
        bars: Int = 8
    ) -> AVAudioPCMBuffer? {
        let beatDuration = 60.0 / Double(bpm)
        let totalBeats = bars * 4
        let totalDuration = Double(totalBeats) * beatDuration
        let totalFrames = AVAudioFrameCount(totalDuration * sampleRate)

        guard totalFrames > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames)
        else { return nil }

        output.frameLength = totalFrames
        guard let outData = output.floatChannelData?[0] else { return nil }

        for i in 0..<Int(totalFrames) { outData[i] = 0 }

        let beatsPerChord = 8

        let layers: [(AVAudioPCMBuffer?, Float)] = [
            (GameplayMusicLayers.generateBass(totalBeats: totalBeats, beatDuration: beatDuration,
                beatsPerChord: beatsPerChord, totalFrames: totalFrames), 0.30),
            (GameplayMusicLayers.generatePad(totalBeats: totalBeats, beatDuration: beatDuration,
                beatsPerChord: beatsPerChord, totalFrames: totalFrames), 0.20),
            (GameplayMusicLayers.generateArpeggio(totalBeats: totalBeats, beatDuration: beatDuration,
                beatsPerChord: beatsPerChord, totalFrames: totalFrames), 0.18),
            (GameplayMusicLayers.generateHiHat(totalBeats: totalBeats, beatDuration: beatDuration,
                totalFrames: totalFrames), 0.12),
            (GameplayMusicLayers.generateKick(totalBeats: totalBeats, beatDuration: beatDuration,
                totalFrames: totalFrames), 0.25)
        ]

        for (maybeBuffer, gain) in layers {
            guard let buf = maybeBuffer, let srcData = buf.floatChannelData?[0] else { continue }
            let count = min(Int(buf.frameLength), Int(totalFrames))
            for i in 0..<count {
                outData[i] += srcData[i] * gain
            }
        }

        MusicUtilities.normalizeBuffer(output)
        return output
    }

    // MARK: - Menu Music

    /// Generates a slow, ambient menu music buffer.
    static func generateMenuMusic(
        bpm: Float = 90,
        bars: Int = 8
    ) -> AVAudioPCMBuffer? {
        let beatDuration = 60.0 / Double(bpm)
        let totalBeats = bars * 4
        let totalDuration = Double(totalBeats) * beatDuration
        let totalFrames = AVAudioFrameCount(totalDuration * sampleRate)

        guard totalFrames > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames)
        else { return nil }

        output.frameLength = totalFrames
        guard let outData = output.floatChannelData?[0] else { return nil }

        for i in 0..<Int(totalFrames) { outData[i] = 0 }

        let beatsPerChord = 8

        let layers: [(AVAudioPCMBuffer?, Float)] = [
            (MenuMusicLayers.generatePad(totalBeats: totalBeats, beatDuration: beatDuration,
                beatsPerChord: beatsPerChord, totalFrames: totalFrames), 0.45),
            (MenuMusicLayers.generateArpeggio(totalBeats: totalBeats, beatDuration: beatDuration,
                beatsPerChord: beatsPerChord, totalFrames: totalFrames), 0.25)
        ]

        for (maybeBuffer, gain) in layers {
            guard let buf = maybeBuffer, let srcData = buf.floatChannelData?[0] else { continue }
            let count = min(Int(buf.frameLength), Int(totalFrames))
            for i in 0..<count {
                outData[i] += srcData[i] * gain
            }
        }

        MusicUtilities.applyDelayEffect(output, delaySeconds: 0.35, feedback: 0.3, mix: 0.25)
        MusicUtilities.normalizeBuffer(output)
        return output
    }
}
