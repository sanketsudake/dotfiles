"""Small, deterministic electric piano and pad bed. No samples or network access."""
import math
import wave

import numpy as np


def compose(seconds, path):
    rate = 24000
    mix = np.zeros((math.ceil(seconds * rate), 2), dtype=np.float32)
    beat = 60 / 82
    chords = [(38, 54, 57, 62, 64), (43, 55, 59, 62, 66),
              (47, 54, 57, 61, 62), (45, 52, 57, 59, 64)]

    def play(midi, start, gain, pan, pad=False):
        offset = round(start * beat * rate)
        if offset >= len(mix):
            return
        piece = mix[offset:offset + round(6 * beat * rate)]
        t = np.arange(len(piece), dtype=np.float32) / rate
        phase = t * 2 * np.pi * 440 * 2 ** ((midi - 69) / 12)
        if pad:
            tone = (np.sin(phase * .9985) + np.sin(phase * 1.0015)) * .5
            tone *= np.minimum(1, t / .64) ** 1.4 * np.exp(-4 * np.maximum(0, t - 3.7 * beat) ** 1.5)
        else:
            tone = np.sin(phase + .46 * np.sin(phase * 2.001) * np.exp(-6 * t))
            tone += .24 * np.sin(phase * 2.002) * np.exp(-1.7 * t)
            tone *= np.exp(-1.26 * t) * (1 - np.exp(-105 * t))
        piece[:, 0] += tone * gain * math.sqrt(1 - pan)
        piece[:, 1] += tone * gain * math.sqrt(1 + pan)

    for bar in range(math.ceil(seconds / (4 * beat))):
        chord = chords[(0, 0, 1, 1, 2, 0, 1, 3)[bar % 8]]
        pos = bar * 4
        play(chord[0], pos, .19, 0, pad=True)
        for j, key in enumerate(chord[1:]):
            pan = (-.45, .19, .45, -.24)[j]
            play(key, pos + .015 * j, .1, pan)
            play(key, pos, .08, -pan, pad=True)
        for offset, j in ((1.5, 3), (2.5, 4), (3, 2)) if bar % 2 == 0 else ((1, 2), (2, 4)):
            play(chord[j], pos + offset, .08, .32)
    mix *= .8 / np.abs(mix).max()
    with wave.open(path, 'wb') as output:
        output.setparams((2, 2, rate, 0, 'NONE', 'not compressed'))
        output.writeframes((mix * 32767).astype('<i2').tobytes())


if __name__ == '__main__':
    import argparse

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('seconds', type=float)
    parser.add_argument('output', help='new WAV file')
    args = parser.parse_args()
    if not math.isfinite(args.seconds) or args.seconds < 1:
        parser.error('specify at least one second')
    with open(args.output, 'xb') as handle:
        compose(args.seconds, handle)
