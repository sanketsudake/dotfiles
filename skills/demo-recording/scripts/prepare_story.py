#!/usr/bin/env python3
"""Turn approved captures and a script into a fresh, editable v2 project."""
import argparse
import json
import math
import os
import subprocess
import wave
from pathlib import Path

from demo.ffmpeg import dur, ff, venc

FPS = 30
RATE = 24000
SAMPLES = RATE // FPS
LEAD = 18 * SAMPLES
TAIL = 21 * SAMPLES
STILLS = {'.png', '.jpg', '.jpeg'}


def check(condition, message):
    if not condition:
        raise ValueError(message)


def seconds(value):
    return type(value) in (int, float) and math.isfinite(value) and value >= 0


def load_story(path, synth):
    story = json.loads(path.read_text())
    check(isinstance(story, dict) and isinstance(story.get('brand'), dict)
          and isinstance(story['brand'].get('name'), str) and story['brand']['name'].strip(),
          'brand.name is required')
    check(not set(story) - {'brand', 'scenes', 'size', 'music'}, 'unknown storyboard key')
    size = story.get('size', [1920, 1080])
    check(isinstance(size, list) and len(size) == 2 and all(
        type(x) is int and 240 <= x <= 7680 and x % 2 == 0 for x in size),
        'size needs two even pixel dimensions from 240 to 7680')
    scenes = story.get('scenes')
    check(isinstance(scenes, list) and scenes, 'provide at least one scene')

    def local(value):
        check(isinstance(value, str) and value, 'expected local file path')
        file = (path.parent / value).resolve()
        check(file.is_file(), f'missing input: {file}')
        return str(file)

    if 'logo' in story['brand']:
        story['brand']['logo'] = local(story['brand']['logo'])
    if story.get('music') not in (None, 'piano'):
        story['music'] = local(story['music'])
    for i, scene in enumerate(scenes, 1):
        check(isinstance(scene, dict) and not set(scene) - {
            'source', 'start', 'end', 'seconds', 'text', 'spoken', 'audio', 'chapter'
        }, f'scene {i}: invalid object or unknown field')
        scene['source'] = local(scene.get('source'))
        if 'audio' in scene:
            scene['audio'] = local(scene['audio'])
        for key in ('text', 'spoken', 'chapter'):
            if key in scene:
                check(isinstance(scene[key], str) and scene[key].strip(), f'scene {i}: empty {key}')
        if 'spoken' in scene:
            check('text' in scene and 'audio' not in scene, f'scene {i}: spoken requires synthesized text')
        if 'text' in scene and 'audio' not in scene:
            check(synth, f'scene {i}: provide audio or use --kokoro MODEL VOICES')
        check('chapter' not in scene or i > 1, 'the opening title is chapter one')
        for key in ('seconds', 'start', 'end'):
            check(seconds(scene.get(key, 0)), f'scene {i}: invalid {key}')
        if 'end' in scene:
            check(scene['end'] > scene.get('start', 0), f'scene {i}: invalid trim')
        if Path(scene['source']).suffix.lower() in STILLS:
            check('start' not in scene and 'end' not in scene, f'scene {i}: cannot trim a still')
    if any('text' in scene for scene in scenes):
        check(all('text' in scene for scene in scenes if 'audio' in scene),
              'include text for each voice recording to avoid partial captions')
    return story, size


def speech(scene, engine, voice, speed):
    if 'audio' in scene:
        raw = subprocess.check_output([
            'ffmpeg', '-v', 'error', '-i', scene['audio'], '-vn', '-ac', '1',
            '-ar', str(RATE), '-f', 's16le', '-'])
        check(any(raw), 'empty or silent narration')
        return raw
    if 'text' not in scene:
        return b''
    import numpy as np
    data, rate = engine.create(scene.get('spoken', scene['text']), voice=voice,
                               speed=speed, lang='en-us')
    check(rate == RATE and np.isfinite(data).all(), 'invalid speech samples')
    active = np.flatnonzero(np.abs(data) > .005)
    check(len(active), 'silent synthesis')
    data = data[max(0, active[0] - 720):active[-1] + 2100]
    data *= min(.83 / np.max(np.abs(data)), .107 / np.sqrt(np.mean(data ** 2)))
    return (data * 32767).astype('<i2').tobytes()


def shot(scene, index, size, minimum):
    """Leave motion at real speed and extend the last frame if speech runs longer."""
    width, height = size
    name = f'shot-{index:03}.mp4'
    source = scene['source']
    still = Path(source).suffix.lower() in STILLS
    args = []
    if still:
        args = ['-loop', '1', '-framerate', str(FPS)]
        minimum = max(minimum, 3 if 'text' not in scene and 'audio' not in scene else 0)
    else:
        start = scene.get('start', 0)
        args = ['-ss', str(start)]
        if 'end' in scene:
            args += ['-t', str(scene['end'] - start)]
    vf = (f'setpts=PTS-STARTPTS,fps={FPS},scale={width}:{height}:force_original_aspect_ratio=decrease,'
          f'pad={width}:{height}:(ow-iw)/2:(oh-ih)/2:color=0x101827,setsar=1')
    target_frames = math.ceil(minimum * FPS)
    limit = ['-frames:v', str(target_frames)] if still else []
    ff(*args, '-i', source, '-an', '-map', '0:v:0', '-vf', vf, *limit, *venc(FPS), name)
    if not subprocess.check_output(['ffprobe', '-v', 'error', '-select_streams', 'v:0',
                                    '-show_entries', 'stream=index', '-of', 'csv=p=0', name]).strip():
        raise ValueError(f'no video frames in scene {index}, check the source and trim')
    frames = round(dur(name) * FPS)
    check(frames > 0, f'empty shot {index}')
    if 'end' in scene:
        requested = scene['end'] - scene.get('start', 0)
        check(frames + 1 >= round(requested * FPS), f'scene {index}: trim exceeds video length')
    if frames < target_frames:
        frames = target_frames
        padded = 'held-' + name
        ff('-i', name, '-vf', 'tpad=stop_mode=clone:stop=-1', '-frames:v', str(frames),
           *venc(FPS), padded)
        name = padded
    return name, frames


def prepare(story, size, engine, args):
    chapters, segments, shots, times = [], [], [], []
    total = 0
    narrated = False
    with wave.open('narration.wav', 'wb') as wav:
        wav.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        for i, scene in enumerate(story['scenes'], 1):
            raw = speech(scene, engine, args.voice, args.speed)
            start = total / FPS
            count = len(raw) // 2
            minimum = max(scene.get('seconds', 0), (LEAD + count + TAIL) / RATE)
            name, frames = shot(scene, i, size, minimum)
            shots.append(f"file '{name}'\n")
            if 'chapter' in scene:
                chapters.append({'cut': start, 'title': scene['chapter']})
            if count:
                narrated = True
            if 'text' in scene:
                # Use measured take boundaries. Word positions within one take are estimates.
                words = scene['text'].split()
                step = count / RATE / len(words)
                a = start + LEAD / RATE
                segments.append({'words': [
                    {'word': word, 'start': a + j * step, 'end': a + (j + 1) * step}
                    for j, word in enumerate(words)]})
            wav.writeframes(bytes(2 * LEAD) + raw + bytes(2 * (frames * SAMPLES - LEAD - count)))
            times.append({'scene': i, 'start': start, 'frames': frames, 'speech': count / RATE})
            total += frames
            print(f'Scene {i} at {start:.2f}s, {frames} frames, {count / RATE:.2f}s voice', flush=True)
    Path('shots.txt').write_text(''.join(shots))
    Path('shots.json').write_text(json.dumps(times, indent=2))
    ff('-f', 'concat', '-i', 'shots.txt', '-c', 'copy', 'picture.mp4')
    check(round(dur('picture.mp4') * FPS) == total, 'joined picture duration changed')
    plan = dict(schema_version=2, brand=story['brand'], out_prefix='demo',
                sources=[{'path': 'picture.mp4'}], voice='none',
                video=dict(width=size[0], height=size[1], fps=FPS, strip={'mode': 'none'}),
                review_times=[s['start'] + s['frames'] / FPS / 2 for s in times],
                chapters=chapters, range=dict(start=0, end=total / FPS - .06),
                exports={'formats': ['chapters', 'srt', 'vtt', 'txt']})
    if narrated:
        ff('-i', 'narration.wav', '-af', 'aformat=channel_layouts=stereo,loudnorm=I=-16:TP=-2:LRA=7',
           '-ar', '48000', 'voice.wav')
        plan['voice'] = {'path': 'narration.wav', 'offset': 0}
    if segments:
        Path('words.json').write_text(json.dumps({'segments': segments}))
        plan['transcript'] = 'words.json'
    music = story.get('music')
    if music:
        if music == 'piano':
            from demo.piano import compose
            compose(total / FPS + 9 + 2.4 * len(chapters), 'piano.wav')
            music = 'piano.wav'
        plan['music'] = dict(path=music, volume=.12)
    Path('plan.json').write_text(json.dumps(plan, indent=2) + '\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('story', type=Path)
    parser.add_argument('output', type=Path, help='new directory for this cut')
    parser.add_argument('--kokoro', nargs=2, metavar=('MODEL', 'VOICES'))
    parser.add_argument('--voice', default='am_michael')
    parser.add_argument('--speed', type=float, default=1.)
    args = parser.parse_args()
    story, size = load_story(args.story, args.kokoro)
    if args.output.exists():
        parser.error(f'File exists: {args.output}. Choose a fresh directory.')
    engine = None
    if args.kokoro:
        from kokoro_onnx import Kokoro
        engine = Kokoro(*args.kokoro)
        check(args.voice in engine.voices, f'unknown voice: {args.voice}')
        check(.5 <= args.speed <= 2, 'speed must be between 0.5 and 2')
    args.output.mkdir(mode=0o700, parents=True, exist_ok=False)
    os.chdir(args.output)
    prepare(story, size, engine, args)


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        raise SystemExit(f'prepare_story: {exc}') from exc
