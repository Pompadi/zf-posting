/// <summary>
/// Processes one event with its own G/L document. Everything happens in the transaction
/// of the caller, who runs this codeunit with Codeunit.Run: an error rolls back the cost
/// entry, the G/L entries and the status together.
/// </summary>
codeunit 50102 "ZF Process Single Event"
{
    Access = Internal;
    TableNo = "ZF Print Event";
    Permissions = tabledata "ZF Print Event" = rm,
                  tabledata "ZF Pair Cost Entry" = ri;

    var
        RunNo: Integer;
        GLEntryCount: Integer;
        IsProcessed: Boolean;
        IsRejected: Boolean;

    trigger OnRun()
    var
        PrintEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        PairCosting: Codeunit "ZF Pair Costing";
        ErrorText: Text;
    begin
        IsProcessed := false;
        IsRejected := false;
        GLEntryCount := 0;

        // Lock the event and look at its status again: another session may have processed it.
        PrintEvent.ReadIsolation := IsolationLevel::UpdLock;
        if not PrintEvent.Get(Rec."Entry No.") then
            exit;
        if PrintEvent.Status <> PrintEvent.Status::New then
            exit;

        if not PairCosting.TryBuildCostEntry(PrintEvent, PairCostEntry, ErrorText) then begin
            PairCosting.MarkError(PrintEvent, ErrorText);
            IsRejected := true;
            exit;
        end;

        PairCostEntry."Entry No." := PairCostEntry.GetNextEntryNo();
        PairCostEntry."G/L Document No." := PairCostEntry."Pair ID";
        PairCostEntry."Processing Run No." := RunNo;
        PairCostEntry.Insert();

        GLEntryCount := PairCosting.PostCost(
            PairCostEntry."Posting Date", PairCostEntry."G/L Document No.",
            CopyStr(PairCostEntry."Event ID", 1, 35), PairCosting.PairDescription(PairCostEntry),
            PairCostEntry."Farm Code", PairCostEntry."Purpose Code",
            PairCostEntry."Material Cost", PairCostEntry."Machine Cost");

        PairCosting.MarkProcessed(PrintEvent, PairCostEntry."Entry No.");
        IsProcessed := true;
    end;

    procedure SetRunNo(NewRunNo: Integer)
    begin
        RunNo := NewRunNo;
    end;

    procedure WasProcessed(): Boolean
    begin
        exit(IsProcessed);
    end;

    procedure WasRejected(): Boolean
    begin
        exit(IsRejected);
    end;

    procedure GetGLEntryCount(): Integer
    begin
        exit(GLEntryCount);
    end;
}
