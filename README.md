# Printed Pair Costing

A Business Central per-tenant extension that receives one event per printed pair of shoes from the production platform (Core), calculates the cost of the pair from material and printer time, and posts it to the general ledger, split by why the pair was printed.

Built with [AL-Go for GitHub](https://github.com/microsoft/AL-Go). The CI/CD workflow builds the apps and runs the tests on every push.

| Folder | What it is |
|---|---|
| `app/` | The extension: API, event log, costing, posting, background processing, role center, permission sets |
| `test/` | Automated tests. They create their own accounts, dimensions, farms, purposes and rates |
| `demo/` | Demo tooling only: a production simulator on the role center and example setup. Not for production |
| `samples/` | Example events and a script that sends them |
| `scripts/` | Local build and test script |

The decisions behind it are in [DECISIONS.md](DECISIONS.md), the use of AI in [AI-NOTES.md](AI-NOTES.md).

## How it works

1. Core sends an event with `POST .../api/zellerfeld/production/v1.0/companies({id})/printedPairEvents`. The call only stores the event. An event that arrives again is answered with the stored one and counted, not stored twice.
2. A job queue entry runs every minute and processes the new events: it checks the content, finds the rate of the farm for the production date, and calculates material and machine cost.
3. Every pair gets a pair cost entry. The cost is posted to the general ledger: debit the account of the purpose, credit material applied and machine cost applied, with farm and purpose as dimensions.
4. An event with wrong or missing data ends with status Error and a message. Finance fixes the cause, for example a missing rate, and chooses **Reprocess**.

## Install

You need a Business Central sandbox or container on the current version, with a W1 or US demo company.

- **From the build:** download the apps from the latest CI/CD run (Actions, artifacts) and publish `app` first, then `demo` if you want the simulator.
- **From source into a local container:**

  ```powershell
  .\scripts\Test-InContainer.ps1 -Container <name> -Credential (Get-Credential) -SymbolPath <folder with the Microsoft symbols>
  ```

  This compiles the three apps, publishes them and runs the tests.

## Set up

1. Switch to the role **Printed Pair Costing** (My Settings).
2. With the demo app: press **Simulate Production** once. The first press creates the accounts, the dimensions FARM and PURPOSE, the farms HAM and AUS, the purposes SOLD, MARKETING and R&D, and example rates.
   Without the demo app: fill in **Costing Setup**, **Print Farms**, **Print Purposes** and **Cost Rates** by hand.
3. On **Costing Setup**, choose **Schedule Background Job**.
4. Give the user Core signs in with the permission set **ZF Core API**. It can hand in events and read their status, and nothing else. Give finance **ZF Finance**.

Example rates: Hamburg 0.04 per gram and 0.05 per minute, Austin 0.05 and 0.06. The sample event (245.5 g, 118 minutes, Hamburg) costs 9.82 + 5.90 = 15.72.

## Send test events

```powershell
# local container, basic authentication
.\samples\Send-Events.ps1 -BaseUrl http://<container name>:7048/BC -Credential (Get-Credential)

# online sandbox, bearer token
.\samples\Send-Events.ps1 -BaseUrl https://api.businesscentral.dynamics.com/v2.0/<tenant>/<environment> -Token $token
```

[samples/README.md](samples/README.md) lists every file and what should happen to it. After at most a minute the events are processed; **Process Now** on the **Printed Pair Events** page does it at once. Then look at:

- **Printed Pair Events**: status and error message of every event
- **Pair Cost Entries**: quantities, rates and cost of every pair; **G/L Entries** shows the posting
- **Processing Runs**: events, duration and SQL statements of every background run

## Posting granularity

**Costing Setup** has two ways to post, and the demo compares them:

| | Detailed | Summarized |
|---|---|---|
| G/L document | One per pair, document no. = pair id | One per run, posting date, farm and purpose |
| Transaction | One per pair | One per block of events (default 500) |
| Cost per pair | Pair cost entry | Pair cost entry, with the number of the G/L document it is part of |

If a summarized block fails, it is rolled back and its events are processed one by one, so only the event that causes the error is affected.

## The simulator

The demo app adds a **Simulate Production** button to the role center. A click creates one event, holding it creates more and more. The events go through the same intake code as the API, without the HTTP call. About 5 % of them are repeats and 3 % have bad content. The first press also creates the example setup if it is missing.

To compare the two ways of posting: hold the button, choose **Process Now** on the role center, switch the granularity on **Costing Setup**, and do the same again. **Last Processing Runs** on the role center shows pairs per second, SQL statements and G/L entries of each run.

## Tests

The tests run in the CI/CD workflow; the results are on the summary page of each run. They cover the posting for each purpose, repeated events, wrong and missing data, rates by date, reprocessing, retries and both posting granularities.
