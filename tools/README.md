# Site tools (QuestHold release)

Run from the site checkout's root. None of these commit or push.

| Command | What it does |
|---|---|
| `bash tools/regen_legal.sh [ref]` | Rebuilds the QuestHold Terms and Privacy pages (English and Spanish, plus the `privacy/` and `terms/` copies, the join and world pages and `.well-known/`) from the app's own text at `ref` of the QuestHold source repo (default `origin/master`; source repo `QH_SRC`, default `C:/SourceControl`), with that repo's own builder, from a clean temporary worktree. Prints the "Last updated" dates. |
| `bash tools/launch.sh live` | The launch switch: sets `data-launch="live"` on both pages' `<body>` (store links on). `soon` sets it back ("Coming soon"). |
