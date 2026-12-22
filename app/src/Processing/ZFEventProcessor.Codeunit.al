/// <summary>
/// One processing run: picks up all new events and processes them the way the setup says.
/// This codeunit owns the transactions. It commits after every event (Per Pair) or after
/// every chunk (Summarized), so an error only ever rolls back that event or chunk.
/// </summary>
codeunit 50104 "ZF Event Processor"
{
    Access = Public;
    Permissions = tabledata "ZF Print Event" = rm,
                  tabledata "ZF Processing Run" = rim;

    var
        Setup: Record "ZF Setup";
        ProcessingRun: Record "ZF Processing Run";

    trigger OnRun()
    begin
        ProcessPending();
    end;

    /// <summary>
    /// Processes all events with status New.
    /// </summary>
    /// <returns>The number of the processing run, or 0 if there was nothing to do.</returns>
    procedure ProcessPending(): Integer
    var
        EntryNos: List of [Integer];
        SqlStatementsBefore: BigInteger;
        SqlRowsReadBefore: BigInteger;
    begin
        if not Setup.Get() then
            exit(0);
        CollectNewEvents(EntryNos);
        if EntryNos.Count() = 0 then
            exit(0);

        ProcessingRun.Init();
        ProcessingRun."Entry No." := 0;
        ProcessingRun."Started At" := CurrentDateTime();
        ProcessingRun."G/L Granularity" := Setup."G/L Granularity";
        if Setup."G/L Granularity" = Setup."G/L Granularity"::Summarized then
            ProcessingRun."Events per Transaction" := Setup."Events per Transaction"
        else
            ProcessingRun."Events per Transaction" := 1;
        ProcessingRun.Events := EntryNos.Count();
        ProcessingRun.Insert();
        Commit();

        SqlStatementsBefore := SessionInformation.SqlStatementsExecuted();
        SqlRowsReadBefore := SessionInformation.SqlRowsRead();

        if Setup."G/L Granularity" = Setup."G/L Granularity"::Summarized then
            ProcessSummarized(EntryNos)
        else
            ProcessPerPair(EntryNos);

        ProcessingRun."Finished At" := CurrentDateTime();
        ProcessingRun."Duration (ms)" := ProcessingRun."Finished At" - ProcessingRun."Started At";
        if ProcessingRun."Duration (ms)" > 0 then
            ProcessingRun."Pairs per Second" := Round(ProcessingRun.Events * 1000 / ProcessingRun."Duration (ms)", 0.1);
        ProcessingRun."SQL Statements" := SessionInformation.SqlStatementsExecuted() - SqlStatementsBefore;
        ProcessingRun."SQL Rows Read" := SessionInformation.SqlRowsRead() - SqlRowsReadBefore;
        ProcessingRun.Modify();
        Commit();

        LogRun();
        exit(ProcessingRun."Entry No.");
    end;

    local procedure CollectNewEvents(var EntryNos: List of [Integer])
    var
        PrintEvent: Record "ZF Print Event";
    begin
        PrintEvent.SetCurrentKey(Status, "Entry No.");
        PrintEvent.SetRange(Status, PrintEvent.Status::New);
        PrintEvent.SetLoadFields("Entry No.");
        PrintEvent.ReadIsolation := IsolationLevel::ReadCommitted;
        if PrintEvent.FindSet() then
            repeat
                EntryNos.Add(PrintEvent."Entry No.");
            until PrintEvent.Next() = 0;
    end;

    local procedure ProcessPerPair(EntryNos: List of [Integer])
    var
        EntryNo: Integer;
    begin
        foreach EntryNo in EntryNos do
            ProcessSingle(EntryNo);
    end;

    local procedure ProcessSummarized(EntryNos: List of [Integer])
    var
        ChunkSize: Integer;
        FirstIndex: Integer;
        LastIndex: Integer;
    begin
        ChunkSize := Setup."Events per Transaction";
        if ChunkSize < 1 then
            ChunkSize := 1;

        FirstIndex := 1;
        while FirstIndex <= EntryNos.Count() do begin
            LastIndex := FirstIndex + ChunkSize - 1;
            if LastIndex > EntryNos.Count() then
                LastIndex := EntryNos.Count();
            ProcessChunk(EntryNos.Get(FirstIndex), EntryNos.Get(LastIndex));
            FirstIndex := LastIndex + 1;
        end;
    end;

    local procedure ProcessChunk(FirstEntryNo: Integer; LastEntryNo: Integer)
    var
        PrintEvent: Record "ZF Print Event";
        ProcessEventChunk: Codeunit "ZF Process Event Chunk";
        FallbackEntryNos: List of [Integer];
        EntryNo: Integer;
    begin
        PrintEvent.SetRange("Entry No.", FirstEntryNo, LastEntryNo);
        ProcessEventChunk.SetRunNo(ProcessingRun."Entry No.");
        if ProcessEventChunk.Run(PrintEvent) then begin
            ProcessingRun.Processed += ProcessEventChunk.GetProcessedCount();
            ProcessingRun.Errors += ProcessEventChunk.GetRejectedCount();
            ProcessingRun."G/L Entries" += ProcessEventChunk.GetGLEntryCount();
            Commit();
            exit;
        end;

        // The chunk was rolled back as a whole. Process its events one by one, so that
        // only the event that causes the error is affected.
        PrintEvent.SetRange(Status, PrintEvent.Status::New);
        PrintEvent.SetLoadFields("Entry No.");
        PrintEvent.ReadIsolation := IsolationLevel::ReadCommitted;
        if PrintEvent.FindSet() then
            repeat
                FallbackEntryNos.Add(PrintEvent."Entry No.");
            until PrintEvent.Next() = 0;
        foreach EntryNo in FallbackEntryNos do
            ProcessSingle(EntryNo);
    end;

    local procedure ProcessSingle(EntryNo: Integer)
    var
        PrintEvent: Record "ZF Print Event";
        ProcessSingleEvent: Codeunit "ZF Process Single Event";
    begin
        PrintEvent."Entry No." := EntryNo;
        ProcessSingleEvent.SetRunNo(ProcessingRun."Entry No.");
        if ProcessSingleEvent.Run(PrintEvent) then begin
            if ProcessSingleEvent.WasProcessed() then
                ProcessingRun.Processed += 1;
            if ProcessSingleEvent.WasRejected() then
                ProcessingRun.Errors += 1;
            ProcessingRun."G/L Entries" += ProcessSingleEvent.GetGLEntryCount();
        end else
            RegisterFailure(EntryNo, GetLastErrorText());
        Commit();
    end;

    /// <summary>
    /// An error was raised while processing, for example a lock timeout or a posting error.
    /// The event stays New and is tried again by the next run, until Max. Attempts is reached.
    /// </summary>
    local procedure RegisterFailure(EntryNo: Integer; ErrorText: Text)
    var
        PrintEvent: Record "ZF Print Event";
    begin
        PrintEvent.ReadIsolation := IsolationLevel::UpdLock;
        if not PrintEvent.Get(EntryNo) then
            exit;
        if PrintEvent.Status <> PrintEvent.Status::New then
            exit;

        PrintEvent.Attempts += 1;
        PrintEvent."Error Message" := CopyStr(ErrorText, 1, MaxStrLen(PrintEvent."Error Message"));
        if PrintEvent.Attempts >= Setup."Max. Attempts" then begin
            PrintEvent.Status := PrintEvent.Status::Error;
            PrintEvent."Processed At" := CurrentDateTime();
            ProcessingRun.Errors += 1;
        end else
            ProcessingRun."Retries Pending" += 1;
        PrintEvent.Modify();
    end;

    local procedure LogRun()
    var
        Dimensions: Dictionary of [Text, Text];
    begin
        Dimensions.Add('granularity', Format(ProcessingRun."G/L Granularity"));
        Dimensions.Add('events', Format(ProcessingRun.Events, 0, 9));
        Dimensions.Add('processed', Format(ProcessingRun.Processed, 0, 9));
        Dimensions.Add('errors', Format(ProcessingRun.Errors, 0, 9));
        Dimensions.Add('retriesPending', Format(ProcessingRun."Retries Pending", 0, 9));
        Dimensions.Add('durationMs', Format(ProcessingRun."Duration (ms)", 0, 9));
        Dimensions.Add('sqlStatements', Format(ProcessingRun."SQL Statements", 0, 9));
        if ProcessingRun.Errors > 0 then
            Session.LogMessage('ZF0002', 'Printed pair processing run finished with errors.', Verbosity::Warning, DataClassification::SystemMetadata, TelemetryScope::ExtensionPublisher, Dimensions)
        else
            Session.LogMessage('ZF0001', 'Printed pair processing run finished.', Verbosity::Normal, DataClassification::SystemMetadata, TelemetryScope::ExtensionPublisher, Dimensions);
    end;
}
