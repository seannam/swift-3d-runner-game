import AVFoundation

/// Synthesizes individual layers for the ambient menu music track.
/// Each static method returns a mono Float32 buffer at 44100 Hz.
enum MenuMusicLayers {

    private static var sr: Double { MusicGenerator.sampleRate }

    // MARK: - Sustained Pad

    /// Warm, sustained chords using triple-detuned sine waves.
    static func generatePad(
        totalBeats: Int,
        beatDuration: Double,
        beatsPerChord: Int,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let menuChords: [[Float]] = [
            [MusicGenerator.c3, MusicGenerator.eb3, MusicGenerator.g3],
            [MusicGenerator.ab2, MusicGenerator.c3, MusicGenerator.eb3],
            [MusicGenerator.eb3, MusicGenerator.g3, MusicGenerator.bb3],
            [MusicGenerator.bb2, MusicGenerator.eb3, MusicGenerator.g3]
        ]

        let chordSamples = Int(Double(beatsPerChord) * beatDuration * sr)
        let fadeSamples = Int(0.15 * sr)

        for chordIdx in 0..<(totalBeats / beatsPerChord) {
            let chord = menuChords[chordIdx % menuChords.count]
            let startSample = chordIdx * chordSamples

            for j in 0..<chordSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let time = Float(j) / Float(sr)

                var sample: Float = 0
                for freq in chord {
                    sample += sinf(time * freq * 2 * .pi) * 0.4
                    sample += sinf(time * freq * 1.002 * 2 * .pi) * 0.3
                    sample += sinf(time * freq * 0.998 * 2 * .pi) * 0.3
                }
                sample /= Float(chord.count * 3)

                var fade: Float = 1.0
                if j < fadeSamples {
                    fade = Float(j) / Float(fadeSamples)
                } else if j > chordSamples - fadeSamples {
                    fade = Float(chordSamples - j) / Float(fadeSamples)
                }

                data[idx] += sample * fade
            }
        }

        return buffer
    }

    // MARK: - Gentle Arpeggio

    /// Slow, one-note-per-beat arpeggios through chord tones, sine wave.
    static func generateArpeggio(
        totalBeats: Int,
        beatDuration: Double,
        beatsPerChord: Int,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let menuArp: [[Float]] = [
            [MusicGenerator.c4, MusicGenerator.eb4, MusicGenerator.g4, MusicGenerator.c5],
            [MusicGenerator.ab3, MusicGenerator.c4, MusicGenerator.eb4, MusicGenerator.ab4],
            [MusicGenerator.eb4, MusicGenerator.g4, MusicGenerator.bb4, MusicGenerator.eb5],
            [MusicGenerator.bb3, MusicGenerator.eb4, MusicGenerator.g4, MusicGenerator.bb4]
        ]

        let noteSamples = Int(beatDuration * sr)
        let env = ADSREnvelope(attack: 0.05, decay: 0.1, sustainLevel: 0.4, release: 0.15)

        for beat in 0..<totalBeats {
            let chordIndex = (beat / beatsPerChord) % menuArp.count
            let notes = menuArp[chordIndex]
            let noteIndex = beat % notes.count
            let freq = notes[noteIndex]

            let startSample = Int(Double(beat) * beatDuration * sr)
            let noteDuration = Float(noteSamples) / Float(sr)

            for j in 0..<noteSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let time = Float(j) / Float(sr)
                let sample = sinf(time * freq * 2 * .pi)
                let amp = MusicUtilities.envelopeAmp(env, time: time, duration: noteDuration)
                data[idx] += sample * amp * 0.5
            }
        }

        return buffer
    }
}
