"""Exercise the installable scripts without model downloads, a browser or credentials."""
import json
import subprocess
import sys
import tempfile
import unittest
import wave
import zipfile
from contextlib import chdir
from pathlib import Path
from types import SimpleNamespace

from demo.ffmpeg import dur, ff
from demo.render import final
from package_demo import inspect_video, read_cues

HERE = Path(__file__).resolve().parent


class StoryTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='demo test ')
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.story = self.root / 'story.json'
        self.cut = self.root / 'cut'
        self.still = self.root / 'data.png'
        ff('-f', 'lavfi', '-i', 'color=teal:size=640x360', '-frames:v', '1', str(self.still))

    def command(self, script, *args, error=None):
        result = subprocess.run([sys.executable, str(HERE / script), *args],
                                capture_output=True, text=True)
        if error:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(error, result.stderr)
        else:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def prepare(self, scenes, error=None, **options):
        self.story.write_text(json.dumps(dict(brand={'name': 'A & B'}, size=[640, 360],
                                              scenes=scenes, **options)))
        self.command('prepare_story.py', self.story, self.cut, error=error)

    def test_silent_and_existing_output(self):
        self.prepare([{'source': 'data.png'}])
        self.assertEqual(json.loads((self.cut / 'plan.json').read_text())['voice'], 'none')
        self.assertFalse((self.cut / 'voice.wav').exists())
        self.prepare([{'source': 'data.png'}], error='File exists')

    def test_invalid_story(self):
        self.prepare([{'source': 'data.png', 'text': 'hello'}], error='provide audio')
        self.prepare([{'source': 'data.png', 'start': 1}], error='cannot trim')
        self.prepare([{'source': 'missing.mov'}], error='missing input')
        self.assertFalse(self.cut.exists())

    def test_bad_trim_or_incomplete_captions(self):
        ff('-f', 'lavfi', '-i', 'testsrc2=s=480x360:d=1', str(self.root / 'take.mp4'))
        self.prepare([{'source': 'data.png', 'text': 'Check the total.', 'audio': 'take.mp4'},
                      {'source': 'data.png', 'audio': 'take.mp4'}], error='partial captions')
        self.prepare([{'source': 'take.mp4', 'end': 4}], error='trim exceeds video length')

    def test_build_and_package(self):
        ff('-f', 'lavfi', '-i', 'testsrc2=s=480x360:d=1', str(self.root / 'take.mp4'))
        ff('-f', 'lavfi', '-i', 'sine=frequency=500:duration=1.6', str(self.root / 'read.wav'))
        self.prepare([{'source': 'data.png'}, {'source': 'take.mp4', 'end': .6,
                      'audio': 'read.wav', 'text': 'Check the mean.', 'chapter': 'Verify'}],
                     music='piano')
        video = self.cut / 'picture.mp4'
        with wave.open(str(self.cut / 'narration.wav')) as wav:
            self.assertAlmostEqual(wav.getnframes() / wav.getframerate(), dur(video), places=4)
        self.assertAlmostEqual(dur(video), 5.9, places=3)
        self.command('build_demo.py', self.cut / 'plan.json')
        self.assertTrue((self.cut / 'verify.png').is_file())
        captions = self.cut / 'demo.srt'
        self.assertIn('Check the mean.', captions.read_text())
        (self.cut / 'private.log').write_text('not for distribution')
        output = self.root / 'offline.zip'
        args = [self.cut / 'demo.mp4', output, '--srt', captions, '--title', 'A < B']
        self.command('package_demo.py', *args)
        with zipfile.ZipFile(output) as package:
            self.assertEqual(set(package.namelist()), {
                'demo.mp4', 'index.html', 'chapters.txt', 'demo.srt', 'transcript.txt'})
            self.assertIn(b'A &lt; B', package.read('index.html'))
            self.assertIn(b'Verify', package.read('chapters.txt'))
            self.assertEqual(package.read('transcript.txt'), b'Check the mean.')
        self.command('package_demo.py', *args, error='File exists')

    def test_final_pads_short_audio(self):
        with chdir(self.root):
            # Simulate a cut whose audio ends 100 ms before the last video frame.
            ff('-f', 'lavfi', '-i', 'color=teal:s=320x180:r=30:d=5',
               '-f', 'lavfi', '-i', 'sine=frequency=500:sample_rate=48000:duration=4.9',
               '-c:v', 'libx264', '-c:a', 'aac', '-ac', '2', 'cut.mp4')
            with self.assertRaisesRegex(ValueError, 'audio and video differ'):
                inspect_video('cut.mp4')

            ff('-f', 'lavfi', '-i', 'sine=frequency=220:duration=5', 'music.wav')
            overlay = HERE / 'fixture/golden-v1/overlays.ass'
            ctx = SimpleNamespace(font_dir='.')
            for music in (None, {'path': 'music.wav'}):
                with self.subTest(music=music):
                    final(ctx, 'demo.mp4', overlay, music)
                    duration, _ = inspect_video('demo.mp4')
                    self.assertAlmostEqual(duration, 5.0, places=3)

    def test_caption_bounds(self):
        cue = '1\n00:00:01,000 --> 00:00:02,000\nWords'
        with self.assertRaises(ValueError):
            read_cues(cue, 1.8)
        with self.assertRaises(ValueError):
            read_cues(cue + '\n\n' + cue, 4)


if __name__ == '__main__':
    unittest.main()
