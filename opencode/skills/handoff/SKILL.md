---
name: Handoff
description: Compact the current session into a handoff file so a fresh session can continue the work. Invoked by the user with @handoff.
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

Write `.scratch/handoff.md` so a fresh session continues without this conversation. Keep it under 300 words and point to things instead of copying them: file paths, commit hashes, command lines. Never paste diffs or logs.

Sections, in this order:

1. **Goal**: one sentence, in the user's terms.
2. **State**: the branch, what is committed, and what is uncommitted (files).
3. **Done**: finished steps, each with how it was verified.
4. **Decisions**: what was decided and why, including the API contract if there is one.
5. **Dead ends**: what was tried and failed, so nobody repeats it.
6. **Next**: the next steps in order. Start with the plan step you were on.
7. **Verify**: the exact commands that prove the work, and their last result.
8. **Open questions**: anything waiting on the user.

Redact secrets. Tell the user the file path and suggest adding `.scratch/` to `.gitignore` if it isn't there.
