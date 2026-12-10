# Site tools (QuestHold release)

Run from the site checkout's root. None of these commit or push.

| Command | What it does |
|---|---|
| `bash tools/regen_legal.sh [ref]` | Rebuilds the QuestHold Terms and Privacy pages (English and Spanish, plus the `privacy/` and `terms/` copies, the join and world pages and `.well-known/`) from the app's own text at `ref` of the QuestHold source repo (default `origin/master`; source repo `QH_SRC`, default `C:/SourceControl`), with that repo's own builder, from a clean temporary worktree. Prints the "Last updated" dates. |
| `bash tools/launch.sh live` | The launch switch: sets `data-launch="live"` on both pages' `<body>` (store links on). `soon` sets it back ("Coming soon"). |
| `python -I tools/place_shots.py <shots_dir>` | Puts the release build's store screenshots into the QuestHold page's marked slots (`<!--shot:NAME-->`, e.g. `00_friends_table`, `02_shake_roll`): converts `<shots_dir>/NAME.png` (use the Play phone set, `play/en`, 1080 x 1920) to WebP in `questhold/img/shots/` and swaps the slot for the picture. `--check` reports only. Needs Pillow. |
