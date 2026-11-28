# Twenty new ways to get from “I said it” to “it’s done”

These are concrete additions in [public release 3.0](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0), not claims of twenty new AI engines. The [main README](../README.md#writing-desk--the-20-additions-in-30) explains each tool and the platform differences.

| # | Addition | Where / check |
|---|---|---|
| 1 | Writing Desk scratchpad | Mac/Windows/Linux; never sends or auto-saves text |
| 2 | Import UTF-8 text | 2 MB boundary; original file untouched |
| 3 | Export a `.txt` draft | Native save dialog / overwrite confirmation |
| 4 | Copy a draft as plain text | Native clipboard action |
| 5 | Literal find | No regex interpretation |
| 6 | Live match count | Regression checks |
| 7 | Match-case option | Regression checks |
| 8 | Replace all literal matches | Replacement `$` is literal, not a template |
| 9 | Undo the last tool action | One-step snapshot; ordinary typing uses native editing |
| 10 | Clean spacing | Preserve wording and paragraph breaks |
| 11 | Straighten typographic quotes | Explicit punctuation conversion |
| 12 | Join lines | Explicit conversion; Undo available |
| 13 | Make a bullet list | Remove existing list prefixes first |
| 14 | Make a numbered list | Ignore empty items |
| 15 | Make a task checklist | Markdown-style `- [ ]` items |
| 16 | Remove consecutive repeated lines | Never delete all repeated statements across a document |
| 17 | Remove leading transcript timestamps | Preserve speaker names and times within sentences |
| 18 | Reading-size selection | Mac/Windows desk; Linux retains system text controls |
| 19 | Quick workspace jump menu | Mac toolbar; native tab navigation remains on others |
| 20 | Saved-note ordering and direct copy | Mac/Windows newest/oldest/title + Copy; existing Linux file picker remains |

**Also refreshed:** supplied notebook/microphone artwork converted into PNG/ICO/ICNS, branded workspace/result card, friendlier project story and privacy-safe screenshots. Status colors remain meaningful rather than recoloured with branding.

## Evidence, not confetti

The pure text transformations have matching Mac, Windows and Python regression fixtures (including accented names and amounts). Public 3.0 passed Mac build/rules, Windows rules/build/self-test and standard-user install checks, plus Linux package/non-root install/GTK startup checks; [evidence and limits](REVIEW-3.0.md). Platform UI/clipboard/file-dialog tests are separate; passing a parser test is not proof of every desktop interaction. Mac is the local hands-on platform. Screenshots show actual production views rendered with labelled synthetic text, not customer notes or a live meeting.

No new feature secretly edits saved notes, uploads text, bypasses security policy or starts a microphone. The Mac scratchpad stays while switching sections; export before quitting. Linux remains preview with the documented gaps.
