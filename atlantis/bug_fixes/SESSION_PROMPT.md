# Session primer for bug_fixes review work

Paste the block below into a new Claude Code session, started in `AtlantisTrunk2025/atlantis`.
Replace `<FILE>` with the review file to work on, e.g. `atmanage/atManageTier.c.md`.

---

```text
We are working through the Atlantis bug review in atlantis/bug_fixes/. This session covers bug_fixes/<FILE>.
Read bug_fixes/SESSION_PROMPT.md ("Rules" and "Per-file procedure") first and follow it exactly.
Then work your way through bug_fixes/<FILE>.
```

---

## Rules

1. **Never commit, stage or push.** Make the changes, then give me the commit text. I commit using GitHub Desktop, which has a Summary field and a Description field.
2. **Act only on my decisions.** Each bug has a ticked option: A (apply the suggested fix), B (fix it differently, as described in my comments), C (not a bug), D (you investigate and report back) or E (defer). My comments override the suggested fix.
   - A or B: make the fix.
   - C or E: leave the code alone and record the outcome.
   - D: investigate and write up the findings plus a proposed fix, but change no code.
   - No tick: skip the bug and list it as unanswered.
   - If a decision needs a choice I haven't made (e.g. "a or b"), propose and wait.
3. **Edit review files in place only.** Never regenerate or reformat them, because my answers are in them. Never re-run any line-number remap.
4. **Find code by its text, not by line number.** Line numbers drift. Use the "Search for:" string in each **Code at issue** block, and re-read the current code before editing. If the code has already changed (e.g. an earlier fix covered it), say so in the Outcome.
5. **Bugs that span files.** Before fixing, check `bug_fixes/CROSS_REFERENCES.md` for bugs that must be fixed together. If a fix touches another file, change it in the same batch and mention it in that file's review md if the bug is listed there.
6. **Code comments.** Mark each change with a short comment of the form `/* <Mon YYYY>: <what and why> (<BUG-ID>) */`, using the current month (e.g. `Nov 2026`). Keep the original code commented out only when it helps.
7. **Keep token use down.** Read only the parts of the source you need (use grep or sed ranges); don't read whole large files. Don't spawn subagents unless they're clearly needed.

## Per-file procedure

1. Read `bug_fixes/<FILE>`: its summary table and every bug's response and comments.
2. For each bug, in ID order, act on my decision as set out in the Rules.
3. **Fill in the Outcome** under each bug, starting `**Outcome:** YYYY-MM-DD.`
   - Give the decision and what was done.
   - Include a search string I can use to find the change.
   - Add any knock-on effects, linked to other bug IDs where relevant.
   - Write it in plain prose; bullets are fine where there are several points.
4. **Update the file's summary table.**
   - Decision column: e.g. `A`, `B`, `C`, `D → proposal`, or `A → needs your choice`.
   - Done column: `[x]` once the bug is fixed or closed.
5. **Build in a scratch copy, never in the tree.** The in-tree `.o` files are owned by root.
   - Copy the tree: `rsync -a --exclude bug_fixes --exclude '*.o' ./ <scratchpad>/buildcopy/`.
   - Then run `./configure && make` there. After the first time, `make` on its own is enough.
   - Report new warnings in the changed files. Ignore the existing misleading-indentation warning in `Tier_Assessment_Free`.
6. **Record the batch.** One review file is one batch, unless I say otherwise.
   - Add a row to the "Progress" table in `bug_fixes/README.md`: next number `NNN`, date, file, IDs done, and a link to the commit text.
   - If the previous batch is committed (check `git log`), note its hash in its row.
7. **Write the commit text** to `bug_fixes/commit_messages/NNN_<sourcefile>_<IDs>.txt`.
   - First line: the Summary, under about 72 characters.
   - Then a blank line, then the Description: one short paragraph per fixed bug, a "Not changed" line for C, D and E items, and the build note.
8. **Final reply.**
   - A table of bugs, my call, and what happened.
   - Anything that needs my decision.
   - The files to include in the commit. Always exclude `Trunk2025.xcworkspace/.../UserInterfaceState.xcuserstate`.
   - The Summary and Description text.
   - The next file in README's "Suggested order".

## Technical notes (verified)

- **Reversed dimensions.**
  - `Util_Alloc_Init_ND_*(d1, ..., dk)` and `allocNd` return an array indexed `[dk]...[d1]`, so `Util_Alloc_Init_2D_Double(a, b, 0)` is indexed `[b][a]`.
  - `Util_Init_2D_Double(arr, dim1, dim2, v)` loops `arr[i<dim1][j<dim2]`, which is not reversed.
- **Freeing.** The int allocators are built on the double ones and frees don't depend on type. There is no `i_free5d`, so use `free5d((double *****)x)`.
- `small_num` = 1e-16 (atlantisboxmodel.h).
- **Init order.** `Harvest_Init` runs before `Assess_Init`, so harvest parameters (`FISHERYtarget`, `q_id`, `mFC_id`) are available during assessment setup.
- **Fleet mapping.** `assess_nf_` (`SP_FISHERYprms[sp][nf][assess_nf_id]`) maps an Atlantis fishery to an assessment fleet. `speciesRPFleetToMetier[f][sp]` and `speciesMetierToRPFleet[sp][nf]` are filled from it, and -1 means "no mapping" (ATS-08).
