# Decisions

> DRAFT written with Claude. To be reworded and confirmed by me before hand-in. Time spent: TODO.

## What I prioritised

1. **Nothing is posted twice, nothing is lost.** This is the one thing finance cannot repair cheaply afterwards. There are two guards. The event id has a unique key, so a repeat is answered with the stored event and counted. And the cost entry, the G/L entries and the status of the event are written in one transaction, so a crash cannot leave a posted event that still looks new. A pair id can also only be costed once.
2. **A bad event must be visible and fixable by finance.** Farm, purpose and size are stored as text and checked in the background, so an unknown value is kept with a clear message and not refused at the door. After the cause is fixed, Reprocess posts it.
3. **Tests for exactly these rules**, running in the AL-Go build: the booking per purpose with exact amounts, repeats, eleven kinds of bad input, rates by date, retries.
4. **Changes without a deployment.** Farms, purposes, rates and accounts are data. A new purpose is one row with an account.
5. **Least privilege.** The user Core signs in with can hand in events and nothing else. Posting runs as the job queue user.

## How the cost is booked (for the controller)

Each farm has standard rates per gram of material and per minute of printer time, valid from a starting date. Example: 245.5 g x 0.04 + 118 min x 0.05 = 9.82 + 5.90 = **15.72**.

| Purpose | Debit | Credit |
|---|---|---|
| Sold | Cost of goods sold, printed pairs | Material applied 9.82, printer cost applied 5.90 |
| Marketing | Marketing expense, samples | same |
| R&D | R&D expense, test prints | same |

- The **purpose decides the debit account**, so the three kinds of pairs are separate lines in the income statement. Farm and purpose are also dimensions on every entry.
- The **credits are "applied" accounts**. Material purchases and printer costs (depreciation, energy, maintenance) are booked as they are today. The applied accounts offset them with the standard cost of what was printed. What remains is the difference between standard and actual cost, which shows when the rates need to change.
- The posting date is the day the pair was finished (UTC). A pair in a closed period is not posted; it waits with a message.
- No VAT and no inventory: every pair is unique and made to order, so there is no stock to value.
- Each pair has a pair cost entry with quantities, rates and cost, and the number of its G/L document.

## Performance at 5,000+ pairs a day

Posting can be **Detailed** (one G/L document and one transaction per pair) or **Summarized** (one document per run, date, farm and purpose; 500 pairs per transaction). Detailed would write about 20,000 G/L entries a day. Summarized keeps the general ledger small and the detail in the pair cost entries. I would run Summarized in production. If a summarized block fails, it is rolled back and processed pair by pair, so one bad event cannot hold up the rest. Measured numbers: TODO after the demo run.

## Assumptions

- One company and one local currency; the farm is a dimension. Austin as its own legal entity in USD would be a second company with the same extension.
- The event format is unchanged. Only a wrong JSON type (for example text in `materialGrams`) is refused by the platform and not stored.
- If Core sends an event id again with different content, the first one counts.

## Left out, on purpose

- **Corrections and reversals** of a posted pair. Needs a rule from finance first.
- **Items and inventory.** Not needed for made-to-order pairs; G/L only is simpler to audit.
- **Automatic scheduling on install.** The job is created with one action on the setup page, so nobody is surprised by a background job.
- **A retention policy** for processed events, alerting on errors beyond the role center cue and telemetry, and translations.
- **Demo tooling** (simulator, example setup) is in its own app, so no load generator ships with the production code. It was extra time on top of the core.
