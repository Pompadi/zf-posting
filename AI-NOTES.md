# AI notes

> DRAFT written with Claude from the session log. Lines marked TODO are mine to confirm, change or delete before hand-in.

## Tools and what I used them for

I used **Claude Code** (Claude Fable 5.2) in the terminal for almost all of the typing. One long session covered:

- a concept and a plan from the brief, before any code
- the AL code of the three apps, the JavaScript control add-in and the tests
- the sample events, the send script and the local build and test script
- running the compiler, publishing to my local container, running the tests and reading the AL-Go build
- drafts of README.md, DECISIONS.md and this file

TODO: other tools (Copilot in VS Code, ChatGPT, …), or state that there were none.

## What I decided myself

- The scope: a small core plus a demo role center with a "Simulate Production" button, and settings that show slow against fast processing.
- Keeping the load generator out of the production app. TODO: confirm this was my call or say the AI proposed it and I agreed.
- The slow setting must be a real way to run the system. I dropped a "task per event" mode after asking what it meant: it would have run the posting as the API user.
- The add-in holds the button only, in the size of a normal role center part. The first version was a full dashboard inside the add-in. I replaced it because it overlapped the tiles next to it at some zoom levels, and because run statistics belong in a normal list part.
- Recreating the repository from the AL-Go template, as the brief asks, after the first one was created empty.
- TODO: the booking logic (purpose decides the debit account, applied accounts on the credit side). Say in one line why I think it is right for Zellerfeld, or what I would ask the controller first.

## What worked well

- **Looking things up instead of guessing.** The signatures of the posting and job queue procedures were read from the BC 29 symbols before they were used. None of them had to be corrected.
- **A fast loop.** Compile, publish to the container, run the tests, fix. The first version compiled and passed after a handful of rounds.
- **Tests that state the rule.** Each test names one rule from the brief and checks exact amounts, for example 245.5 g and 118 minutes giving 9.82 + 5.90 = 15.72.
- **Checking the real endpoint.** The sample events were sent over HTTP to the container, not only through test code.

## Where the AI was wrong

| What | How it was found | What was done |
|---|---|---|
| Used `Assert.IsSubstring`, which does not exist in Library Assert | Compiler error | Replaced with `Text.Contains` |
| Put several objects in one file; its own script to split them then deleted a page | CodeCop warning, then a compiler error | Page written again, one object per file |
| Planned a "cache lookups" switch and a "task per event" trigger for the slow setting | My question about what "background task" meant | Both dropped; the settings differ in G/L granularity and transaction size |
| Asked for a 900 px wide add-in that could not shrink, so it overlapped the tiles | I saw it in the role center | Add-in reduced to the button, width follows the column |
| Assumed the container answers on `localhost` | Connection error | Uses the container name |
| Test object ids collided with another app in my container | Publish error | Ids moved; no effect on the AL-Go build |
| Wrote "a few dozen G/L entries a day" for summarized posting in my demo notes | Its own re-read | Corrected to "at most 24 per run" |
| Told me to click "Use this template" when the button was not shown to me | I could not find it | Used the direct link to the same dialog |

The pattern: the AI was reliable where the compiler or a test could check it, and weakest on things only a person sees, such as layout in the real client.

## What I checked myself

- The role center and the button in the real web client, at different zoom levels.
- TODO: that I read and understand the posting code (`ZF Pair Costing`) and the transaction handling (`ZF Event Processor`), and can change them in the call.
- TODO: the booking of one event by hand, from the event to the pair cost entry to the four G/L entries.
- TODO: the comparison of detailed and summarized posting with real numbers.
- TODO: the green AL-Go run and its test results.

## What was verified by running it, and what was not

- All three apps compile with CodeCop, UICop and PerTenantExtensionCop without warnings.
- 12 tests pass in a local BC 29 container and in the AL-Go build.
- Sent to the real endpoint: valid events are stored, a repeat returns the first event with `duplicateReceipts` 1, an event without `eventId` and one with a wrong type are refused.
- Not verified: processing through the job queue entry itself (the tests call the processor directly), and behaviour in an online sandbox. TODO: update after I have run the job queue once.
