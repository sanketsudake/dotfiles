# Edit an existing recording

Keep the original intact.
Use a fresh directory per cut and the filename selected on disk.
Some macOS recording names contain a narrow no-break space before AM or PM.
A shell glob can find them when a typed name fails.

## Inspect and prepare

```bash
S="{baseDir}/scripts"
"$S/probe.sh" "$RAW" "$WORK"
cd "$WORK"
cp "$S/../assets/example-plan.json" plan.json
```

Read the measurements and inspect the generated images.
Set the source, brand, video and range in [plan.json](plan-schema.md).
Remove example operations and any music or transcript fields whose files do not yet exist.
Set a unique `out_prefix`.
All relative inputs resolve from the plan's work directory.

| Observation | Treatment |
| --- | --- |
| Variable frame rate | Edit on the constant-rate master. Check the beginning and end for drift. |
| Browser tabs or address bar | Measure chrome height on the full-size frame. Use `video.chrome_top` and matching `strip.height` with crop mode. |
| Terminal, mobile or IDE | Use `strip.mode` of `none` or `pad`. Keep the native aspect ratio and even dimensions. |
| Retina capture | Keep native pixels unless a lower resolution is requested. Check the smallest deliverable separately. |
| Silent tutorial | Set `voice` to `"none"`. Omit the transcript and skip voice processing. |
| Multiple clips | Put the files in order in `sources` with optional trims. Run the prepare stage before measuring narration. |
| Separate mic | Measure the offset with a shared clap or transient. Use the same offset in the plan and voice processing command. |

```bash
uv run --with "pillow>=10" "$S/build_demo.py" plan.json prepare
# Only for separate audio with a common reference inside the selected window
uv run --with numpy "$S/voice-offset.py" src.mov "$MIC" --window 0:10
```

The prepare stage identifies the right input for voice processing.
A positive offset delays the track.
A negative offset drops its early audio.
For multiple clips, use the joined source as the reference.

## Clean and transcribe the voice

For embedded audio in a single untrimmed clip, use the following commands.
For other sources, substitute the input and offset printed by the prepare stage.
Transcribe the aligned WAV so its timestamps match the picture.

```bash
"$S/voice-chain.sh" src.mov voice.wav --target -16
ffmpeg -i voice.wav -vn -ac 1 -ar 16000 audio16k.wav
"$S/transcribe.sh" audio16k.wav whisper
```

- Start at −16 LUFS for team sharing, −14 for streaming or −23 for broadcast.
  Match the plan's loudness target.
  Check the level after mixing and encoding.
- Compare the same quiet half-second in a gap before and after cleanup.
  Inspect short rumbles with a spectrogram.
  Apply `--window a:b` only to the affected interval and `--dip a:b` only to speech-free noise.
  See [the filter recipes](ffmpeg-recipes.md) for measurements.
- The transcription helper uses MLX on Apple Silicon and faster-whisper elsewhere.
  The first run can download a model.
  Use `--print` to inspect the command and `--language` to override detection.
  Set `transcript` to `whisper/audio16k.json` after checking the word times.
  Use `caption_fixes` to correct product names.

## Make the edit

```bash
uv run --with "pillow>=10" "$S/build_demo.py" plan.json gaps
```

- **Chapter cards** belong at topic changes in real pauses.
  Leave room for the dissolve on each side.
  Use a label alone when a card would interrupt speech.
- **Speed-ups** mute the accelerated section.
  Reserve them for silent loading or waiting.
  Show a badge when elapsed time affects the claim.
- **Zooms** should already contain the target when they begin.
  Start below 1.3× and inspect the before and after crops at full scale.
- **Callouts** should explain a consequence that the screen alone does not convey.
  Time each to the relevant words.
  Keep them clear of captions and controls.
- **Cuts** remove mistakes.
  Keep cuts clear of other time operations and inspect both sides of the join.
  Check whether captions or labels that started inside the cut disappeared.
- **Holds** freeze a result while the voice continues.
  Check that the frame does not hide the next action.
- **Redactions** use opaque boxes in master pixels after cropping or padding.
  Blur is suitable only for cosmetic masking.
  Cover the full interval, including motion, scroll and transitions.
  Remove sensitive content from speech, captions and metadata too.
- **Music** is optional.
  For an original instrumental bed, run the piano helper below for at least the full edited duration.
  Set `music` to `{"path":"piano.wav","volume":0.12}`.
  Check the ducked mix on actual speech.

```bash
uv run --with numpy "$S/demo/piano.py" 180 piano.wav
```

## Render and revise

```bash
uv run --with "pillow>=10" "$S/build_demo.py" plan.json
```

The full build runs master, cards, segments, concatenation, overlays, final exports and verification.
Use `review_times` to add master timestamps to the verification sheet.
The time map accounts for cuts, speed changes and overlapping dissolves.

- For changed overlays or corrected captions, rerun `ass final verify`.
- For a music-only change, rerun `final verify`.
- For new sources, bumpers, trims, narration, masking or timing, use a new work directory.
  Normalized files and bumpers are cached by filename.
- Keep the plan, timeline, aligned WAV and overlay files private for revisions.
  Follow [delivery checks](delivery.md) for every final variant.
