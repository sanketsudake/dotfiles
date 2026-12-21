---
name: demo-recording
description: >-
  Record and edit software demos from live workflows, screenshots or existing footage.
  Use for product walkthroughs, storyboards, voice-over, music, captions, redaction and shareable video exports.
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "3.0"
---

# Record a software demo

Show someone completing a task and checking the result.
Choose the shortest path that meets the request.
Keep originals and previous deliveries intact.
Run commands in a fresh private work directory outside version control.
Use Python 3.11+, uv or a virtual environment, ffprobe and FFmpeg with libass, drawtext and libx264.
Replace `{baseDir}` with the absolute directory containing this file.

## Choose a starting point

- **New walkthrough** — [Plan and capture](references/capture.md) the working product.
  Use [the storyboard workflow](references/storyboard.md) to assemble clips, screenshots and optional narration.
- **Existing recording** — [Measure and edit](references/editing.md) the footage.
  Keep the original voice unless the user wants a replacement.
  Preserve a portrait recording's aspect ratio.
- **Revision** — reuse the saved story, plan and sources.
  For a new voice, measure the new speech before timing the pictures.
  For a music change, reuse the approved cut.
  For a redaction, rebuild from the source and review every exported variant.

## Produce the cut

1. Infer the audience, destination, time budget and desired action from the request.
   Reuse the product's names, visual identity and real examples.
   Ask only for missing decisions that change the result.
2. Keep sign-in, private tabs, credentials and unrelated notifications out of frame.
   Prefer a clean retake over masking.
   Label simulations, time compression and unimplemented proposals accurately.
3. Both workflows feed the same [edit plan](references/plan-schema.md).
   Check the plan and a short sample before a long encode.
   Use [FFmpeg recipes](references/ffmpeg-recipes.md) for audio repair, timing or filter changes.
4. [Verify and deliver](references/delivery.md) requested outputs.
   Inspect the rendered UI and final audio.
   State which checks were automated and what still needs review.
   Keep distribution separate from rendering.

For an edit-only request, skip unrelated production steps.
For a planning request, return a shot list with the proof required for each claim.
