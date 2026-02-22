import AVFoundation

/// Synthesizes individual layers for the gameplay background music track.
/// Each static method returns a mono Float32 buffer at 44100 Hz.
enum GameplayMusicLayers {

    private static var sr: Double { MusicGenerator.sampleRate }

    // MARK: - Bass Line

    /// Root notes of the chord on each beat using sine + square for warmth.
    static func generateBass(
        totalBeats: Int,
        beatDuration: Double,
        beatsPerChord: Int,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let roots = MusicGenerator.bassRoots

        for beat in 0..<totalBeats {
            let chordIndex = (beat / beatsPerChord) % roots.count
            let freq = roots[chordIndex]
            let startSample = Int(Double(beat) * beatDuration * sr)
            let noteSamples = Int(beatDuration * sr * 0.9)
            let noteDuration = Float(noteSamples) / Float(sr)
            let env = ADSREnvelope(attack: 0.01, decay: 0.05, sustainLevel: 0.8, release: 0.05)

            for j in 0..<noteSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let time = Float(j) / Float(sr)
                let sine = sinf(time * freq * 2 * .pi)
                let phase = (time * freq).truncatingRemainder(dividingBy: 1.0)
                let square: Float = phase < 0.5 ? 1.0 : -1.0
                let sample = sine * 0.7 + square * 0.3
                let amp = MusicUtilities.envelopeAmp(env, time: time, duration: noteDuration)
                data[idx] += sample * amp
            }
        }

        return buffer
    }

    // MARK: - Chord Pad

    /// Sustained detuned sine waves for each chord tone.
    static func generatePad(
        totalBeats: Int,
        beatDuration: Double,
        beatsPerChord: Int,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let chords = MusicGenerator.chordProgression
        let chordSamples = Int(Double(beatsPerChord) * beatDuration * sr)
        let fadeSamples = Int(0.05 * sr)

        for chordIdx in 0..<(totalBeats / beatsPerChord) {
            let chord = chords[chordIdx % chords.count]
            let startSample = chordIdx * chordSamples

            for j in 0..<chordSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let time = Float(j) / Float(sr)

                var sample: Float = 0
                for freq in chord {
                    let detune: Float = 1.003
                    sample += sinf(time * freq * 2 * .pi) * 0.5
                    sample += sinf(time * freq * detune * 2 * .pi) * 0.5
                }
                sample /= Float(chord.count * 2)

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

    // MARK: - Arpeggio

    /// 16th-note arpeggios of chord tones, triangle wave.
    static func generateArpeggio(
        totalBeats: Int,
        beatDuration: Double,
        beatsPerChord: Int,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let arpNotes = MusicGenerator.arpeggioNotes
        let sixteenthDuration = beatDuration / 4.0
        let totalSixteenths = totalBeats * 4
        let sixteenthSamples = Int(sixteenthDuration * sr)
        let env = ADSREnvelope(attack: 0.005, decay: 0.02, sustainLevel: 0.4, release: 0.03)

        for step in 0..<totalSixteenths {
            let beat = step / 4
            let chordIndex = (beat / beatsPerChord) % arpNotes.count
            let notes = arpNotes[chordIndex]
            let noteIndex = step % notes.count
            let freq = notes[noteIndex]

            let startSample = Int(Double(step) * sixteenthDuration * sr)
            let noteDuration = Float(sixteenthSamples) / Float(sr)

            for j in 0..<sixteenthSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let time = Float(j) / Float(sr)
                let phase = (time * freq).truncatingRemainder(dividingBy: 1.0)
                let sample: Float
                if phase < 0.25 {
                    sample = 4.0 * phase
                } else if phase < 0.75 {
                    sample = 2.0 - 4.0 * phase
                } else {
                    sample = -4.0 + 4.0 * phase
                }
                let amp = MusicUtilities.envelopeAmp(env, time: time, duration: noteDuration)
                data[idx] += sample * amp
            }
        }

        return buffer
    }

    // MARK: - Hi-Hat

    /// Noise bursts on 8th notes with accent on downbeats.
    static func generateHiHat(
        totalBeats: Int,
        beatDuration: Double,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let eighthDuration = beatDuration / 2.0
        let totalEighths = totalBeats * 2
        let hitSamples = Int(0.03 * sr)

        for step in 0..<totalEighths {
            let startSample = Int(Double(step) * eighthDuration * sr)
            let isAccent = (step % 4 == 0)
            let volume: Float = isAccent ? 1.0 : 0.5

            for j in 0..<hitSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let progress = Float(j) / Float(hitSamples)
                let env = (1.0 - progress) * (1.0 - progress)
                data[idx] += Float.random(in: -1.0...1.0) * env * volume
            }
        }

        return buffer
    }

    // MARK: - Kick Drum

    /// Low sine sweep (150Hz -> 40Hz) on beats 1 and 3.
    static func generateKick(
        totalBeats: Int,
        beatDuration: Double,
        totalFrames: AVAudioFrameCount
    ) -> AVAudioPCMBuffer? {
        guard let buffer = MusicUtilities.makeBuffer(frameCount: totalFrames),
              let data = buffer.floatChannelData?[0]
        else { return nil }

        let kickSamples = Int(0.12 * sr)

        for beat in 0..<totalBeats {
            let beatInBar = beat % 4
            guard beatInBar == 0 || beatInBar == 2 else { continue }

            let startSample = Int(Double(beat) * beatDuration * sr)
            var phase: Float = 0

            for j in 0..<kickSamples {
                let idx = startSample + j
                guard idx < Int(totalFrames) else { break }
                let t = Float(j) / Float(kickSamples)
                let freq: Float = 150.0 - 110.0 * t
                let env = (1.0 - t) * (1.0 - t)
                let sample = sinf(phase * 2 * .pi) * env
                data[idx] += sample

                phase += freq / Float(sr)
                if phase >= 1.0 { phase -= 1.0 }
            }
        }

        return buffer
    }
}
