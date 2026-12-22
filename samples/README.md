# Sample events

Send them with `Send-Events.ps1`, in file name order.

| File | What happens |
|---|---|
| `01-valid-sold-ham.json` | Stored, then posted to cost of goods sold: 245.5 g x 0.04 + 118 min x 0.05 = 15.72 |
| `02-valid-marketing-ham.json` | Stored, then posted to marketing expense |
| `03-valid-rnd-aus.json` | Stored, then posted to R&D expense with the Austin rates |
| `04-duplicate-of-01.json` | Answered with the event that already exists. Its `duplicateReceipts` goes up by one. Nothing is posted again |
| `10-fail-unknown-farm.json` | Stored. Ends in Error: farm "MUC" is not set up |
| `11-fail-unknown-purpose.json` | Stored. Ends in Error: purpose "Giveaway" is not set up |
| `12-fail-negative-grams.json` | Stored. Ends in Error: materialGrams must be greater than zero |
| `13-fail-missing-pair-id.json` | Stored. Ends in Error: pairId is missing |
| `14-fail-future-date.json` | Stored. Ends in Error: producedAt is in the future |
| `15-fail-no-rate-for-date.json` | Stored. Ends in Error: no cost rate for the farm on that date. Add a rate and choose Reprocess |
| `16-fail-pair-costed-twice.json` | Stored. Ends in Error: pair P-100001 was already costed with evt-0001 |
| `20-rejected-missing-event-id.json` | Refused with HTTP 400 and not stored: without eventId a repeat cannot be recognised |
| `21-rejected-wrong-type.json` | Refused with HTTP 400 by Business Central and not stored: materialGrams is not a number |

"Stored" means the call answers with HTTP 201 and status `New`. The outcome is set by the background run and is visible on the Printed Pair Events page, or with a GET on the same endpoint.
