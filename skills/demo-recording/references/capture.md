# Record a working product

## Pick a story the audience can check

- Start with one decision or problem.
  For a new audience, identify the user, task and product in the first ten seconds.
- For an executive walkthrough, show the institutional outcome and the controls that make it possible.
  For a technical walkthrough, follow one input through the UI, execution and verification.
- Build a shot list with a stable ID, operator role, precondition, action, visible proof, spoken line and source file.
  Carry one example across scenes.
  Budget roughly 130–150 spoken English words per minute, then time the actual voice.
- Separate access approval, execution and revocation if they use different roles.
  Label sample data, mock devices and future features.
  A queued request proves scheduling behavior.
  It cannot establish physical throughput.
- End with the decision or next action that the evidence supports.
  Prefer a short focused demo over a tour of every tab.

| Shot | Action | Evidence to hold on screen | Voice-over |
| --- | --- | --- | --- |
| Request | A researcher requests one day of access | Project, site and pending state | Maya needs one day of access to compare the readings. |
| Review | A lead approves the request | Expiry and confirmed membership | The project lead decides how long Maya can use this site. |
| Run | Maya runs the calculation | Completed job and numeric output | The four readings average 22.5. |
| Verify | Repeat the calculation in a notebook | Matching value | A colleague can check the result independently. |

Use the product's actual result.
Substitute a different verified example if the run changes.

## Prepare the session

1. Find the project's startup instructions and existing smoke checks.
   Verify the exact build, roles and sample data required for the shots.
   Keep an already working environment intact unless a reset is requested.
2. Use a private run directory.
   Keep captures, scratch logs, voice assets and release files separate.
   Use synthetic records and a dedicated project where available.
   Use separate approved profiles for concurrent roles or change roles between takes.
3. Follow the host's browser rules.
   With Helium and agent-browser, use the attach-helium workflow when available.
   Get session consent, pin the intended tab and use the same session across commands.
   Pause for the user at login and passkey prompts.
   Keep authentication, password managers, tokens and private notifications out of frame.
   Never open credential files, cluster connection profiles or private downloads during a take.
4. Rehearse a read-only path first.
   For requests, jobs and other writes, check current state before retrying.
   Reuse an existing successful take when a retry would duplicate a change.
   Restore only temporary state created for this recording and only within the approved scope.

## Capture one action per take

- A 16:9 viewport at 1920 × 1080 or 1280 × 720 is a useful desktop starting point.
  Keep the UI scale consistent.
  Check text at the smallest intended playback size.
  Leave room for captions away from buttons and values.
- Use a stable view for the before state, a single deliberate action and a readable result.
  Keep a second of stillness at both ends.
  Wait for observable state changes.
  Record the UI in motion for actions and use a clean still for dense results.
- In a session where the attach skill has defined `AB`, confirm the target before recording.
  Some agent-browser versions start a fresh context.
  Recheck the account, site and selected tab after starting.
  Stop the recorder if the context changed or a sign-in screen appeared.

```bash
AB snapshot -i
AB record start "$TAKES/run.webm"
AB snapshot -i
# Use fresh refs to perform the approved action and wait for its result.
AB screenshot "$TAKES/result.png"
AB record stop
ffprobe -v error -show_entries stream=codec_type,width,height:format=duration "$TAKES/run.webm"
```

If recording is unavailable, capture the actual before and after states and describe the result as a screenshot walkthrough.
For terminals, use a clean shell, a short prompt and large type.
Disable command tracing and keep environment dumps and credentials off screen.

## Review before editing

- Inspect the first, action and final frames.
  Check for hover menus, wrong roles, stale values, cropped content and sensitive information.
  Replace failed takes before proceeding.
- Keep the shot list and source files together.
  Retake a changed scene under a new filename.
  Recheck downstream proof if the inputs changed.
- The bundled [storyboard workflow](storyboard.md) runs locally.
  If the user requests [storyboard-to-video-system](https://github.com/0xSero/storyboard-to-video-system),
  use a separate compatible spec in its checkout.
  Map approved frames to stable IDs, order them in a scenario and use measured frame counts for the segments.
  Use its local `python -m storyboard check` and `python -m storyboard sheet STYLE` on prepared frames.
  Keep the captured UI as evidence.
  Remote workers, generated transitions and publication are independent operations.
