page 50350 "ZF Simulator Part"
{
    Caption = 'Production Simulator';
    PageType = CardPart;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            usercontrol(Simulator; "ZF Simulate Production")
            {
                trigger ControlReady()
                begin
                    SendStats();
                end;

                trigger ProduceRequested(Quantity: Integer; DuplicatePercent: Integer; BadPercent: Integer)
                var
                    Created: Integer;
                begin
                    if Quantity > 0 then
                        Created := ProductionSimulator.Produce(Quantity, DuplicatePercent, BadPercent);
                    CurrPage.Simulator.BatchDone(Created);
                    SendStats();
                end;

                trigger ProcessRequested()
                begin
                    // A background session, so the page stays usable while a long run works.
                    if not IsRunActive() then
                        StartSession(ProcessingSessionId, Codeunit::"ZF Event Processor");
                    SendStats();
                end;

                trigger PresetRequested(Preset: Text)
                var
                    Setup: Record "ZF Setup";
                begin
                    Setup.GetOrCreate();
                    if Preset = 'A' then
                        Setup.Validate("G/L Granularity", Setup."G/L Granularity"::"Per Pair")
                    else begin
                        Setup.Validate("G/L Granularity", Setup."G/L Granularity"::Summarized);
                        if Setup."Events per Transaction" < 2 then
                            Setup.Validate("Events per Transaction", 500);
                    end;
                    Setup.Modify(true);
                    SendStats();
                end;

                trigger SetupRequested()
                var
                    DemoSetup: Codeunit "ZF Demo Setup";
                begin
                    DemoSetup.CreateSetup();
                    SendStats();
                end;

                trigger StatsRequested()
                begin
                    SendStats();
                end;
            }
        }
    }

    var
        ProductionSimulator: Codeunit "ZF Production Simulator";
        ProcessingSessionId: Integer;

    local procedure IsRunActive(): Boolean
    begin
        if ProcessingSessionId = 0 then
            exit(false);
        exit(IsSessionActive(ProcessingSessionId));
    end;

    local procedure SendStats()
    var
        Setup: Record "ZF Setup";
        PrintEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        ProcessingRun: Record "ZF Processing Run";
        DemoSetup: Codeunit "ZF Demo Setup";
        Stats: JsonObject;
        Runs: JsonArray;
        Run: JsonObject;
        RunCount: Integer;
    begin
        // Dirty reads on purpose: the numbers are for display, and must not wait for a run.
        PrintEvent.ReadIsolation := IsolationLevel::ReadUncommitted;
        PairCostEntry.ReadIsolation := IsolationLevel::ReadUncommitted;
        ProcessingRun.ReadIsolation := IsolationLevel::ReadUncommitted;

        Stats.Add('setupComplete', DemoSetup.IsSetupComplete());
        if Setup.Get() and (Setup."G/L Granularity" = Setup."G/L Granularity"::Summarized) then
            Stats.Add('preset', 'B')
        else
            Stats.Add('preset', 'A');
        Stats.Add('eventsPerTransaction', Setup."Events per Transaction");
        Stats.Add('running', IsRunActive());

        PrintEvent.SetCurrentKey(Status, "Entry No.");
        PrintEvent.SetRange(Status, PrintEvent.Status::New);
        Stats.Add('waiting', PrintEvent.Count());
        PrintEvent.SetRange(Status, PrintEvent.Status::Processed);
        Stats.Add('processed', PrintEvent.Count());
        PrintEvent.SetRange(Status, PrintEvent.Status::Error);
        Stats.Add('errors', PrintEvent.Count());
        PrintEvent.SetRange(Status);
        PrintEvent.CalcSums("Duplicate Receipts");
        Stats.Add('duplicates', PrintEvent."Duplicate Receipts");

        PairCostEntry.SetCurrentKey("Purpose Code", "Posting Date");
        PairCostEntry.CalcSums("Total Cost");
        Stats.Add('totalCost', PairCostEntry."Total Cost");

        ProcessingRun.Ascending(false);
        if ProcessingRun.FindSet() then
            repeat
                Clear(Run);
                Run.Add('no', ProcessingRun."Entry No.");
                if ProcessingRun."G/L Granularity" = ProcessingRun."G/L Granularity"::Summarized then
                    Run.Add('preset', 'B')
                else
                    Run.Add('preset', 'A');
                Run.Add('events', ProcessingRun.Events);
                Run.Add('durationMs', ProcessingRun."Duration (ms)");
                Run.Add('pairsPerSecond', ProcessingRun."Pairs per Second");
                Run.Add('sqlStatements', ProcessingRun."SQL Statements");
                Run.Add('glEntries', ProcessingRun."G/L Entries");
                Run.Add('finished', ProcessingRun."Finished At" <> 0DT);
                Runs.Add(Run);
                RunCount += 1;
            until (ProcessingRun.Next() = 0) or (RunCount >= 8);
        Stats.Add('runs', Runs);

        CurrPage.Simulator.UpdateStats(Stats);
    end;
}
