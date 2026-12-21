# Assemble a scripted demo

Use this path for a sequence of approved screenshots and screen clips with new narration or silence.
It discards audio embedded in clips.
Use [the existing recording workflow](editing.md) to preserve a presenter's voice.

## Set up the story

Copy [example-story.json](../assets/example-story.json) beside the captures.
Replace the example product, filenames and script.
Use local paths relative to the story file.
Choose a new output directory for each revision.
The helper refuses to overwrite an existing directory.

| Field | Use |
| --- | --- |
| `brand` | Use the [edit plan brand](plan-schema.md) with at least a name. Give the opening card a specific outcome and the ending card a next action. |
| `size` | Optional even pixel dimensions such as `[1280,720]`. Default is 1920 × 1080 at 30 fps. |
| `music` | Omit for silence under the voice. Use a cleared local music file or `"piano"` for a generated electric piano and pad track. |
| `scenes` | Ordered array. Each scene needs a `source` PNG, JPEG or video. |
| `start`, `end` | Optional video trim in source seconds. Review the exact range before including a clip. |
| `seconds` | Minimum screen time. Speech and untrimmed motion can extend it. |
| `text` | One short captioned line per take. With no `audio`, this requests synthesis. |
| `spoken` | Optional pronunciation of the same line for synthesis. Keep technical spelling and numbers in `text`. |
| `audio` | A local voice recording for this scene. For captions, supply the exact words for every recorded voice take. Omit both for a silent scene. |
| `chapter` | Insert a chapter card before this scene. The opening title already marks the first chapter. |

## Time the voice and picture

Use the speaker and language requested for this project.
For synthesized English, test a short sample containing product names, initials and numbers.
Use a stock voice instead of imitating an identifiable speaker.
Provide ready-to-use local audio for other languages or synthesis engines.
Keep the same voice, pace and recording conditions across retakes.

For supplied takes or silent shots, the following also supports optional piano generation.

```bash
S="{baseDir}/scripts"
uv run --with numpy "$S/prepare_story.py" story.json cut-01
```

For local English synthesis, set `MODEL` and `VOICES` to a trusted matching pair of Kokoro ONNX model and voice files.
For example, use `kokoro-v1.0.onnx` and `voices-v1.0.bin` from the [Kokoro ONNX releases](https://github.com/thewh1teagle/kokoro-onnx/releases).
Check the model and voice usage terms for the intended distribution.
The helper loads local files and does not fetch weights.
Use `am_michael` for a male sample or `af_heart` for a female sample when present in the voice bank.

```bash
S="{baseDir}/scripts"
uv run --python 3.13 --with kokoro-onnx==0.6.1 "$S/prepare_story.py" story.json cut-01 \
  --kokoro "$MODEL" "$VOICES" --voice am_michael --speed 1
```

- Inspect `shots.json`, `picture.mp4` and `voice.wav` when present.
  The helper reserves 0.6 seconds before each voice take and at least 0.7 seconds after it.
  It holds the last frame if the clip ends early.
  A silent still stays visible for at least three seconds.
  If the result appears too late, split the action and result into separate shots.
- Caption start and end times use actual take boundaries.
  Word times inside each take are estimates.
  For exact word timing, transcribe the aligned voice track and point `transcript` at the corrected word timestamps.
- Check `plan.json` for the generated chapter boundaries and review times.
  Set optional zooms, redactions, callouts, preview and downscale exports there.
  Times in the plan use the assembled picture before title cards, except the preview range.
- When changing voice, repeat preparation in a new directory.
  Use `shots.json` to move any custom overlays and redactions to the correct scene.
  Never reuse old caption timings without checking them.

## Render

```bash
uv run --with "pillow>=10" "$S/build_demo.py" cut-01/plan.json
```

The editor writes the main MP4, optional captioned and music-free versions, chapter metadata and a verification sheet.
For the piano track, the initial gain is 0.12 with speech ducking.
Measure the delivered mix.
Adjust `music.volume` to suit a different track.
Rerun `final verify` for a gain-only change.
Follow [delivery checks](delivery.md) before sharing.
