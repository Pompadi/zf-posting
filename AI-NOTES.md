# AI notes

## Tools and what I used them for

I built this with **Claude Code** (Claude Fable 5.2) in the terminal. I used it to turn the brief into a plan, to write the AL code, the control add-in and the tests, and to run the loop of compiling, publishing to my local container and testing. It also drafted the documentation, which I then edited.

TODO: name other tools, or delete this line.

## What I steered

- The scope: a small core, plus a demo role center with a "Simulate Production" button and two settings that show slow against fast processing.
- The slow setting had to be a real way to run the system. I dropped a proposed "task per event" mode: it would have run the posting as the API user, who must not be able to post.
- The add-in holds the button only, in the size of a normal role center part. The first version was a dashboard inside the add-in. Run statistics now sit in a standard list part.
- TODO: one line on the booking logic, in my words.

## What worked

- The signatures of the posting and job queue procedures were read from the BC 29 symbols before use, not written from memory. None had to be corrected.
- Each test states one rule from the brief and checks exact amounts, for example 245.5 g and 118 minutes giving 9.82 + 5.90 = 15.72.
- The sample events were sent to the real endpoint, not only through test code.

## Where the AI was wrong

| What | How it was found | What was done |
|---|---|---|
| Called an assert function that does not exist in Library Assert | Compiler | Replaced |
| Proposed a "task per event" mode and a cache switch for the slow setting | My review of the concept | Dropped; the settings differ in G/L granularity and transaction size |
| Built an add-in with a fixed width that overlapped the tiles next to it | I saw it in the web client | Reduced to the button; the width follows the column |

The AI was reliable where the compiler or a test could check its work. It was weakest on what only a person sees, such as layout in the real client.

## What I checked myself

- The role center and the button in the web client, at different zoom levels.
- TODO: the posting code and the transaction handling, read line by line.
- TODO: one event by hand, from the event to the pair cost entry to the four G/L entries.
- TODO: detailed against summarized posting, with measured numbers.

## Verified by running it

- The three apps compile with CodeCop, UICop and PerTenantExtensionCop without warnings.
- 12 tests pass in a local BC 29 container and in the AL-Go build.
- At the real endpoint: valid events are stored, a repeat returns the first event with `duplicateReceipts` 1, an event without `eventId` or with a wrong type is refused.
- Not verified: processing through the job queue entry itself (the tests call the processor directly), and an online sandbox.
