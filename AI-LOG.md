# AI log

Running notes for AI-NOTES.md. One line per thing the AI got wrong or that had to be checked. Not the final document.

## 2026-12-22, Claude Code (Claude Fable 5.2), first build session

Used for: concept, all AL code of the three apps, the control add-in, the tests, the sample events, the local build and test script.

Where the AI was wrong, and how it was found:

- Used `Assert.IsSubstring`, which does not exist in Library Assert. Found by the compiler (AL0132). Replaced with `Text.Contains`.
- Wrote several objects into one file. CodeCop AA0215 flagged it. The script the AI wrote to split the files then deleted one page, because the new file had the same name as the old one. Found by the next compile (AL0185). The page was written again.
- Planned a "cache lookups" setting and a "task per event" trigger for the slow setting. Dropped both: with `Codeunit.Run` per event there is no cache to switch off, and a task per event would run as the API user, who must not be able to post.
- Chose test object ids 50300+, which collided with another app in the local container. Moved to 50400+. Not relevant for the AL-Go build, which uses a clean container.
- Assumed the local container is reachable on `localhost:7048`. It is reachable by its container name.

Checked by running, not by reading:

- Method signatures (`Gen. Jnl.-Post Line`.RunWithCheck, `Gen. Jnl.-Check Line`.DateNotAllowed, DimensionManagement.GetDimensionSetID, Job Queue Entry.ScheduleRecurrentJobQueueEntryWithFrequency) were looked up in the BC 29 symbols before use.
- All three apps compile with CodeCop, UICop and PerTenantExtensionCop without warnings.
- 12 tests pass in a local BC 29 container (CRONUS DE). This includes the rollback of a failed summarized chunk, which was the part the AI was least sure about under test isolation.
- The sample events were sent to the real endpoint of the container: valid events are stored, the repeat returns the first event with `duplicateReceipts` 1, the event without `eventId` and the one with a wrong type are refused.

Not checked yet:

- The role center and the Simulate Production add-in have not been opened in a browser.
- The AL-Go pipeline has not run. The repository is local only.
- Processing through the job queue (as opposed to calling the processor from a test).
