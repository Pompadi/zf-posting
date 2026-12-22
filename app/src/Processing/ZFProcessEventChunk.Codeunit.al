/// <summary>
/// Processes the new events in the filter of Rec in one transaction and posts one G/L
/// document per posting date, farm and purpose. Every pair still gets its own cost entry,
/// which carries the number of the G/L document it is part of.
/// </summary>
codeunit 50103 "ZF Process Event Chunk"
{
    Access = Internal;
    TableNo = "ZF Print Event";
    Permissions = tabledata "ZF Print Event" = rm,
                  tabledata "ZF Pair Cost Entry" = ri;

    var
        RunNo: Integer;
        ProcessedCount: Integer;
        RejectedCount: Integer;
        GLEntryCount: Integer;
        SummaryDescriptionTxt: Label 'Printed pairs %1 %2', Comment = '%1 = farm code, %2 = purpose code';
        SummaryDocumentNoTxt: Label 'PPC-%1', Locked = true;
        RunReferenceTxt: Label 'RUN %1', Locked = true;

    trigger OnRun()
    var
        PrintEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        TempSummary: Record "ZF Pair Cost Entry" temporary;
        PairCosting: Codeunit "ZF Pair Costing";
        NextEntryNo: Integer;
        ErrorText: Text;
    begin
        ProcessedCount := 0;
        RejectedCount := 0;
        GLEntryCount := 0;

        PrintEvent.CopyFilters(Rec);
        PrintEvent.ReadIsolation := IsolationLevel::UpdLock;
        if not PrintEvent.FindSet() then
            exit;
        NextEntryNo := PairCostEntry.GetNextEntryNo();

        repeat
            if PrintEvent.Status = PrintEvent.Status::New then
                if PairCosting.TryBuildCostEntry(PrintEvent, PairCostEntry, ErrorText) then begin
                    PairCostEntry."Entry No." := NextEntryNo;
                    NextEntryNo += 1;
                    PairCostEntry."G/L Document No." := AddToSummary(TempSummary, PairCostEntry);
                    PairCostEntry."Processing Run No." := RunNo;
                    PairCostEntry.Insert();
                    PairCosting.MarkProcessed(PrintEvent, PairCostEntry."Entry No.");
                    ProcessedCount += 1;
                end else begin
                    PairCosting.MarkError(PrintEvent, ErrorText);
                    RejectedCount += 1;
                end;
        until PrintEvent.Next() = 0;

        TempSummary.Reset();
        if TempSummary.FindSet() then
            repeat
                GLEntryCount += PairCosting.PostCost(
                    TempSummary."Posting Date", TempSummary."G/L Document No.",
                    StrSubstNo(RunReferenceTxt, RunNo),
                    StrSubstNo(SummaryDescriptionTxt, TempSummary."Farm Code", TempSummary."Purpose Code"),
                    TempSummary."Farm Code", TempSummary."Purpose Code",
                    TempSummary."Material Cost", TempSummary."Machine Cost");
            until TempSummary.Next() = 0;
    end;

    local procedure AddToSummary(var TempSummary: Record "ZF Pair Cost Entry" temporary; PairCostEntry: Record "ZF Pair Cost Entry"): Code[20]
    begin
        TempSummary.Reset();
        TempSummary.SetRange("Posting Date", PairCostEntry."Posting Date");
        TempSummary.SetRange("Farm Code", PairCostEntry."Farm Code");
        TempSummary.SetRange("Purpose Code", PairCostEntry."Purpose Code");
        if TempSummary.FindFirst() then begin
            TempSummary."Material Cost" += PairCostEntry."Material Cost";
            TempSummary."Machine Cost" += PairCostEntry."Machine Cost";
            TempSummary.Modify();
            exit(TempSummary."G/L Document No.");
        end;

        // The document number comes from the first cost entry of the group, so it is unique
        // without a number series.
        TempSummary.Init();
        TempSummary."Entry No." := PairCostEntry."Entry No.";
        TempSummary."Pair ID" := Format(PairCostEntry."Entry No.", 0, 9);
        TempSummary."Posting Date" := PairCostEntry."Posting Date";
        TempSummary."Farm Code" := PairCostEntry."Farm Code";
        TempSummary."Purpose Code" := PairCostEntry."Purpose Code";
        TempSummary."Material Cost" := PairCostEntry."Material Cost";
        TempSummary."Machine Cost" := PairCostEntry."Machine Cost";
        TempSummary."G/L Document No." := CopyStr(StrSubstNo(SummaryDocumentNoTxt, Format(PairCostEntry."Entry No.", 0, 9)), 1, MaxStrLen(TempSummary."G/L Document No."));
        TempSummary.Insert();
        exit(TempSummary."G/L Document No.");
    end;

    procedure SetRunNo(NewRunNo: Integer)
    begin
        RunNo := NewRunNo;
    end;

    procedure GetProcessedCount(): Integer
    begin
        exit(ProcessedCount);
    end;

    procedure GetRejectedCount(): Integer
    begin
        exit(RejectedCount);
    end;

    procedure GetGLEntryCount(): Integer
    begin
        exit(GLEntryCount);
    end;
}
