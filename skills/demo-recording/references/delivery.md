# Review and hand off a demo

## Check the final files

- Inspect `verify.png` from the editor.
  Use direct seeks at the start, action, result and end of any sensitive scene.
  Check one frame on either side of cuts and redactions.
  Review the captioned variant separately.
  A contact sheet cannot prove that every sensitive frame is covered.
- Check captions at the smallest delivery size.
  Keep at most two lines and leave room for the result.
  Compare names, quantities, units and limitations against the UI and the script.
  If the user asked for a silent cut, verify that it has no audible narration or music.
- Read the editor's warnings.
  Aim for audio and video durations within 50 ms, integrated loudness within 1 LU of the requested target and true peak below −1 dBTP.
  For a narrated team demo, start at −16 LUFS.
  Measure the ducked music separately on a speech section and a pause.
  Listen for clipped words, wrong pronunciations, pumping or distracting transitions if audio review is available.
  An automated transcription checks intelligibility and omissions but cannot assess the performance.
- Verify each requested resolution and preview by decoding it.
  For a shorter social cut, keep one complete action and its result.
  Confirm that any preview still makes sense without the opening narration.

```bash
ffmpeg -v error -xerror -i demo.mp4 -map 0:v:0 -map 0:a:0 -f null -
ffmpeg -hide_banner -nostats -i demo.mp4 -vn -af ebur128=peak=true -f null -
ffmpeg -v error -ss 4.5 -i demo-captions.mp4 -frames:v 1 caption-check.png
```

## Deliver only the reviewed outputs

For team sharing, prefer a fast-start H.264/AAC MP4.
Offer a smaller copy or a short preview when useful.
To add optional exports, set this field in the edit plan, using a preview range inside the final duration.

```json
{"exports":{"height":720,"preview":{"from":0,"to":15},"formats":["srt","txt","vtt","chapters"]}}
```

Use the offline archive helper for a team package.
Pair the clean video with its matching SRT to enable switchable captions.
Omit `--srt` for silent or burned-in-only versions.

```bash
python3 "{baseDir}/scripts/package_demo.py" cut-01/demo.mp4 team.zip \
  --title "Research workspace" --srt cut-01/demo.srt
```

The helper checks full decoding, stream lengths, chapter order and caption bounds.
It reads chapter times from the MP4 and includes only the selected video, offline player and applicable text files.
It refuses to overwrite an archive.
Extract to a new directory and open `index.html` to check play, seek and captions.
Review the file list, visible UI, spoken audio, transcript and metadata for sensitive material.
Keep project files, raw takes, model weights, logs and account information private.

Give the user the main file first, then any requested variants.
State the duration, resolution, voice source, simulations and outstanding checks.
Publishing or sending the files requires user authorization.
