#!/usr/bin/env python3
"""Check a reviewed MP4 and optional SRT. Build a self-contained offline ZIP."""
import argparse
import html
import json
import re
import subprocess
import zipfile
from pathlib import Path

from demo.verify import AV_TOLERANCE


def inspect_video(path):
    info = json.loads(subprocess.check_output([
        'ffprobe', '-v', 'error', '-show_chapters', '-show_entries',
        'stream=codec_type,codec_name,duration', '-of', 'json', str(path)]))
    streams = {s['codec_type']: s for s in info['streams']}
    video, audio = streams['video'], streams['audio']
    if (video['codec_name'], audio['codec_name']) != ('h264', 'aac'):
        raise ValueError('expected H.264 and AAC')
    duration = float(video['duration'])
    audio_duration = float(audio['duration'])
    if abs(audio_duration - duration) > AV_TOLERANCE:
        raise ValueError(f'audio and video differ by more than {AV_TOLERANCE * 1000:g} ms '
                         f'(audio {audio_duration:.3f}s, video {duration:.3f}s)')
    marks = []
    previous = 0
    for c in info.get('chapters', []):
        start, end = float(c['start_time']), float(c['end_time'])
        if not previous <= start < end <= duration + AV_TOLERANCE:
            raise ValueError('chapter does not fit the video')
        marks.append((start, c['tags']['title']))
        previous = end
    subprocess.run(['ffmpeg', '-v', 'error', '-xerror', '-i', str(path), '-map', '0:v:0',
                    '-map', '0:a:0', '-f', 'null', '-'], check=True)
    return duration, marks


def read_cues(text, duration):
    def timestamp(value):
        h, m, s, ms = map(int, re.split('[:,]', value))
        if m >= 60 or s >= 60 or ms >= 1000:
            raise ValueError('invalid timestamp')
        return h * 3600 + m * 60 + s + ms / 1000

    cues = []
    previous = 0
    for block in re.split(r'\n\s*\n', text.strip()):
        _, times, caption = block.split('\n', 2)
        start, end = map(timestamp, times.split(' --> '))
        if not caption.strip() or not previous <= start < end <= duration:
            raise ValueError(f'overlapping, empty or out-of-range caption at {times}')
        cues.append((start, end, ' '.join(caption.split())))
        previous = end
    return cues


def clock(seconds):
    minutes, sec = divmod(int(seconds), 60)
    return f'{minutes:02d}:{sec:02d}'


def player(title, marks, cues):
    buttons = ''.join(f'<button data-at="{t}">{clock(t)} &nbsp; {html.escape(name)}</button>'
                      for t, name in marks)
    # Keep text as data. An SRT cue may contain arbitrary markup.
    data = json.dumps(cues).replace('<', r'\u003c')
    return f"""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title>
<style>
body{{font:16px/1.5 system-ui;background:#0b1220;color:white;max-width:80rem;margin:auto;padding:3vw}}
video{{width:100%;max-height:74vh}} nav{{display:flex;gap:.6rem;flex-wrap:wrap;margin:1rem 0}}
button{{border:1px solid #365267;background:none;color:#b4f6ed;padding:.7rem 1rem;font:inherit;
border-radius:.5rem;cursor:pointer}}button:hover,button[aria-current=true]{{background:#184252}}
</style>
<h1>{html.escape(title)}</h1><video controls playsinline src="demo.mp4"></video>
<nav aria-label="Chapters">{buttons}</nav>
<script>
const video=document.querySelector('video'), buttons=[...document.querySelectorAll('button')];
for (const b of buttons) b.onclick=()=>{{video.currentTime=Number(b.dataset.at); video.play()}};
video.ontimeupdate=()=>{{
  const active=buttons.filter(b=>Number(b.dataset.at)<=video.currentTime).pop();
  for(const b of buttons) b.setAttribute('aria-current',String(b===active));
}};
const cues={data};
if(cues.length){{
  const track=video.addTextTrack('captions','Captions');
  for(const [a,b,text] of cues) track.addCue(new VTTCue(a,b,text));
  track.mode='showing';
}}
</script></html>"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('video', type=Path)
    parser.add_argument('archive', type=Path)
    parser.add_argument('--title', required=True)
    parser.add_argument('--srt', type=Path)
    args = parser.parse_args()
    duration, marks = inspect_video(args.video.resolve())
    text = args.srt.read_text(encoding='utf-8-sig') if args.srt else ''
    cues = read_cues(text, duration) if args.srt else []
    with zipfile.ZipFile(args.archive, 'x') as package:
        package.write(args.video, 'demo.mp4')
        package.writestr('index.html', player(args.title, marks, cues))
        if marks:
            package.writestr('chapters.txt', ''.join(f'{clock(t)} {s}\n' for t, s in marks))
        if cues:
            package.writestr('demo.srt', text)
            package.writestr('transcript.txt', '\n'.join(s for _, _, s in cues))
    with zipfile.ZipFile(args.archive) as package:
        if package.testzip() is not None:
            raise ValueError('ZIP verification failed')
    print(f'{duration:.2f}s, {len(marks)} chapters, {len(cues)} cues. Verified {args.archive}')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as exc:
        raise SystemExit(f'package_demo: {exc}') from exc
