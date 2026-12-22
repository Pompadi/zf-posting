/// <summary>
/// Validates one event, calculates its cost and posts cost to the general ledger.
/// It never commits. The caller decides where a transaction starts and ends.
/// One instance caches setup, rates and dimension sets for as long as it lives.
/// </summary>
codeunit 50101 "ZF Pair Costing"
{
    Access = Internal;
    Permissions = tabledata "ZF Print Event" = rm,
                  tabledata "ZF Pair Cost Entry" = r;

    var
        Setup: Record "ZF Setup";
        GLSetup: Record "General Ledger Setup";
        TempRateCache: Record "ZF Cost Rate" temporary;
        DimSetCache: Dictionary of [Text, Integer];
        DateAllowedCache: Dictionary of [Date, Boolean];
        SetupRead: Boolean;
        SetupIncompleteErr: Label 'The Printed Pair Costing Setup is incomplete: the applied accounts must be filled in.';
        PairIdMissingErr: Label 'pairId is missing.';
        PairIdTooLongErr: Label 'pairId "%1" is longer than %2 characters and cannot be used as a document number.', Comment = '%1 = pair id, %2 = maximum length';
        FarmMissingErr: Label 'farm is missing.';
        FarmUnknownErr: Label 'farm "%1" is not set up as a print farm.', Comment = '%1 = farm as sent by Core';
        PurposeMissingErr: Label 'purpose is missing.';
        PurposeUnknownErr: Label 'purpose "%1" is not set up as a print purpose.', Comment = '%1 = purpose as sent by Core';
        PurposeAccountMissingErr: Label 'Print purpose %1 has no debit account.', Comment = '%1 = purpose code';
        GramsInvalidErr: Label 'materialGrams must be greater than zero, but is %1.', Comment = '%1 = grams';
        MinutesInvalidErr: Label 'printMinutes must be greater than zero, but is %1.', Comment = '%1 = minutes';
        ProducedAtMissingErr: Label 'producedAt is missing.';
        ProducedAtFutureErr: Label 'producedAt %1 is in the future.', Comment = '%1 = date and time';
        NoRateErr: Label 'There is no cost rate for farm %1 on %2.', Comment = '%1 = farm code, %2 = date';
        DateNotAllowedErr: Label 'Posting date %1 is not within the allowed posting period.', Comment = '%1 = date';
        PairAlreadyCostedErr: Label 'Pair %1 was already costed with event %2. A pair is costed once.', Comment = '%1 = pair id, %2 = event id';
        PairDescriptionTxt: Label 'Printed pair %1, %2 size %3', Comment = '%1 = pair id, %2 = design id, %3 = size';

    /// <summary>
    /// Checks the event and fills PairCostEntry (without entry no. and document no.).
    /// A problem with the content of the event is returned as text and not raised as an error.
    /// </summary>
    procedure TryBuildCostEntry(PrintEvent: Record "ZF Print Event"; var PairCostEntry: Record "ZF Pair Cost Entry"; var ErrorText: Text): Boolean
    var
        Farm: Record "ZF Farm";
        PrintPurpose: Record "ZF Print Purpose";
        ExistingCostEntry: Record "ZF Pair Cost Entry";
        PostingDate: Date;
        MaterialRate: Decimal;
        MachineRate: Decimal;
    begin
        ErrorText := '';
        ReadSetup();
        if (Setup."Material Applied Account" = '') or (Setup."Machine Applied Account" = '') then
            exit(Fail(ErrorText, SetupIncompleteErr));

        if PrintEvent."Pair ID" = '' then
            exit(Fail(ErrorText, PairIdMissingErr));
        if StrLen(PrintEvent."Pair ID") > MaxStrLen(PairCostEntry."Pair ID") then
            exit(Fail(ErrorText, StrSubstNo(PairIdTooLongErr, PrintEvent."Pair ID", MaxStrLen(PairCostEntry."Pair ID"))));

        if PrintEvent.Farm = '' then
            exit(Fail(ErrorText, FarmMissingErr));
        if StrLen(PrintEvent.Farm) > MaxStrLen(Farm.Code) then
            exit(Fail(ErrorText, StrSubstNo(FarmUnknownErr, PrintEvent.Farm)));
        if not Farm.Get(CopyStr(PrintEvent.Farm, 1, MaxStrLen(Farm.Code))) then
            exit(Fail(ErrorText, StrSubstNo(FarmUnknownErr, PrintEvent.Farm)));

        if PrintEvent.Purpose = '' then
            exit(Fail(ErrorText, PurposeMissingErr));
        if StrLen(PrintEvent.Purpose) > MaxStrLen(PrintPurpose.Code) then
            exit(Fail(ErrorText, StrSubstNo(PurposeUnknownErr, PrintEvent.Purpose)));
        if not PrintPurpose.Get(CopyStr(PrintEvent.Purpose, 1, MaxStrLen(PrintPurpose.Code))) then
            exit(Fail(ErrorText, StrSubstNo(PurposeUnknownErr, PrintEvent.Purpose)));
        if PrintPurpose."Debit Account No." = '' then
            exit(Fail(ErrorText, StrSubstNo(PurposeAccountMissingErr, PrintPurpose.Code)));

        if PrintEvent."Material Grams" <= 0 then
            exit(Fail(ErrorText, StrSubstNo(GramsInvalidErr, PrintEvent."Material Grams")));
        if PrintEvent."Print Minutes" <= 0 then
            exit(Fail(ErrorText, StrSubstNo(MinutesInvalidErr, PrintEvent."Print Minutes")));

        if PrintEvent."Produced At" = 0DT then
            exit(Fail(ErrorText, ProducedAtMissingErr));
        if PrintEvent."Produced At" > CurrentDateTime() then
            exit(Fail(ErrorText, StrSubstNo(ProducedAtFutureErr, PrintEvent."Produced At")));

        PostingDate := UtcDate(PrintEvent."Produced At");
        if not GetRate(Farm.Code, PostingDate, MaterialRate, MachineRate) then
            exit(Fail(ErrorText, StrSubstNo(NoRateErr, Farm.Code, PostingDate)));
        if not IsPostingDateAllowed(PostingDate) then
            exit(Fail(ErrorText, StrSubstNo(DateNotAllowedErr, PostingDate)));

        ExistingCostEntry.SetCurrentKey("Pair ID");
        ExistingCostEntry.SetRange("Pair ID", CopyStr(PrintEvent."Pair ID", 1, MaxStrLen(ExistingCostEntry."Pair ID")));
        ExistingCostEntry.SetLoadFields("Event ID");
        if ExistingCostEntry.FindFirst() then
            exit(Fail(ErrorText, StrSubstNo(PairAlreadyCostedErr, PrintEvent."Pair ID", ExistingCostEntry."Event ID")));

        PairCostEntry.Init();
        PairCostEntry."Event ID" := PrintEvent."Event ID";
        PairCostEntry."Pair ID" := CopyStr(PrintEvent."Pair ID", 1, MaxStrLen(PairCostEntry."Pair ID"));
        PairCostEntry."Design ID" := PrintEvent."Design ID";
        PairCostEntry.Size := PrintEvent.Size;
        PairCostEntry."Farm Code" := Farm.Code;
        PairCostEntry."Purpose Code" := PrintPurpose.Code;
        PairCostEntry."Posting Date" := PostingDate;
        PairCostEntry."Produced At" := PrintEvent."Produced At";
        PairCostEntry."Material Grams" := PrintEvent."Material Grams";
        PairCostEntry."Print Minutes" := PrintEvent."Print Minutes";
        PairCostEntry."Material Cost per Gram" := MaterialRate;
        PairCostEntry."Machine Cost per Minute" := MachineRate;
        PairCostEntry."Material Cost" := Round(PrintEvent."Material Grams" * MaterialRate, GLSetup."Amount Rounding Precision");
        PairCostEntry."Machine Cost" := Round(PrintEvent."Print Minutes" * MachineRate, GLSetup."Amount Rounding Precision");
        PairCostEntry."Total Cost" := PairCostEntry."Material Cost" + PairCostEntry."Machine Cost";
        exit(true);
    end;

    /// <summary>
    /// Posts: debit the account of the purpose, credit material applied and machine cost applied.
    /// </summary>
    /// <returns>The number of G/L entries created.</returns>
    procedure PostCost(PostingDate: Date; DocumentNo: Code[20]; ExternalDocumentNo: Code[35]; Description: Text; FarmCode: Code[10]; PurposeCode: Code[20]; MaterialCost: Decimal; MachineCost: Decimal) GLEntryCount: Integer
    var
        Farm: Record "ZF Farm";
        PrintPurpose: Record "ZF Print Purpose";
        DimensionSetId: Integer;
    begin
        ReadSetup();
        Farm.Get(FarmCode);
        PrintPurpose.Get(PurposeCode);
        PrintPurpose.TestField("Debit Account No.");
        Setup.TestField("Material Applied Account");
        Setup.TestField("Machine Applied Account");
        DimensionSetId := GetDimensionSetId(Farm."Dimension Value Code", PrintPurpose."Dimension Value Code");

        GLEntryCount += PostLine(PostingDate, DocumentNo, ExternalDocumentNo, Description, PrintPurpose."Debit Account No.", Setup."Material Applied Account", MaterialCost, DimensionSetId);
        GLEntryCount += PostLine(PostingDate, DocumentNo, ExternalDocumentNo, Description, PrintPurpose."Debit Account No.", Setup."Machine Applied Account", MachineCost, DimensionSetId);
    end;

    procedure PairDescription(PairCostEntry: Record "ZF Pair Cost Entry"): Text
    begin
        exit(StrSubstNo(PairDescriptionTxt, PairCostEntry."Pair ID", PairCostEntry."Design ID", PairCostEntry.Size));
    end;

    procedure MarkProcessed(var PrintEvent: Record "ZF Print Event"; CostEntryNo: Integer)
    begin
        PrintEvent.Status := PrintEvent.Status::Processed;
        PrintEvent."Error Message" := '';
        PrintEvent."Processed At" := CurrentDateTime();
        PrintEvent."Cost Entry No." := CostEntryNo;
        PrintEvent.Modify();
    end;

    procedure MarkError(var PrintEvent: Record "ZF Print Event"; ErrorText: Text)
    begin
        PrintEvent.Status := PrintEvent.Status::Error;
        PrintEvent."Error Message" := CopyStr(ErrorText, 1, MaxStrLen(PrintEvent."Error Message"));
        PrintEvent."Processed At" := CurrentDateTime();
        PrintEvent.Modify();
    end;

    local procedure PostLine(PostingDate: Date; DocumentNo: Code[20]; ExternalDocumentNo: Code[35]; Description: Text; DebitAccountNo: Code[20]; CreditAccountNo: Code[20]; Amount: Decimal; DimensionSetId: Integer): Integer
    var
        GenJournalLine: Record "Gen. Journal Line";
        DimensionManagement: Codeunit DimensionManagement;
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
    begin
        if Amount = 0 then
            exit(0);

        GenJournalLine.Init();
        GenJournalLine."Posting Date" := PostingDate;
        GenJournalLine."Document Date" := PostingDate;
        GenJournalLine."Document No." := DocumentNo;
        GenJournalLine."External Document No." := ExternalDocumentNo;
        GenJournalLine.Description := CopyStr(Description, 1, MaxStrLen(GenJournalLine.Description));
        // The account numbers are assigned, not validated, so that no posting groups are
        // copied from the accounts: this is an internal cost posting without VAT.
        GenJournalLine."Account Type" := GenJournalLine."Account Type"::"G/L Account";
        GenJournalLine."Account No." := DebitAccountNo;
        GenJournalLine."Bal. Account Type" := GenJournalLine."Bal. Account Type"::"G/L Account";
        GenJournalLine."Bal. Account No." := CreditAccountNo;
        GenJournalLine.Validate(Amount, Amount);
        GenJournalLine."Source Code" := Setup."Source Code";
        GenJournalLine."Dimension Set ID" := DimensionSetId;
        DimensionManagement.UpdateGlobalDimFromDimSetID(DimensionSetId, GenJournalLine."Shortcut Dimension 1 Code", GenJournalLine."Shortcut Dimension 2 Code");
        // RunWithCheck keeps the standard checks: direct posting, blocked accounts,
        // allowed posting dates and mandatory dimensions.
        GenJnlPostLine.RunWithCheck(GenJournalLine);
        exit(2);
    end;

    local procedure GetDimensionSetId(FarmDimensionValue: Code[20]; PurposeDimensionValue: Code[20]) DimensionSetId: Integer
    var
        TempDimensionSetEntry: Record "Dimension Set Entry" temporary;
        DimensionManagement: Codeunit DimensionManagement;
        CacheKey: Text;
    begin
        CacheKey := FarmDimensionValue + '|' + PurposeDimensionValue;
        if DimSetCache.Get(CacheKey, DimensionSetId) then
            exit;

        AddDimension(TempDimensionSetEntry, Setup."Farm Dimension Code", FarmDimensionValue);
        AddDimension(TempDimensionSetEntry, Setup."Purpose Dimension Code", PurposeDimensionValue);
        if not TempDimensionSetEntry.IsEmpty() then
            DimensionSetId := DimensionManagement.GetDimensionSetID(TempDimensionSetEntry);
        DimSetCache.Add(CacheKey, DimensionSetId);
    end;

    local procedure AddDimension(var TempDimensionSetEntry: Record "Dimension Set Entry" temporary; DimensionCode: Code[20]; DimensionValueCode: Code[20])
    var
        DimensionValue: Record "Dimension Value";
    begin
        if (DimensionCode = '') or (DimensionValueCode = '') then
            exit;
        if TempDimensionSetEntry.Get(0, DimensionCode) then
            exit;
        DimensionValue.Get(DimensionCode, DimensionValueCode);
        TempDimensionSetEntry.Init();
        TempDimensionSetEntry."Dimension Set ID" := 0;
        TempDimensionSetEntry."Dimension Code" := DimensionCode;
        TempDimensionSetEntry."Dimension Value Code" := DimensionValueCode;
        TempDimensionSetEntry."Dimension Value ID" := DimensionValue."Dimension Value ID";
        TempDimensionSetEntry.Insert();
    end;

    local procedure GetRate(FarmCode: Code[10]; ProductionDate: Date; var MaterialRate: Decimal; var MachineRate: Decimal): Boolean
    var
        CostRate: Record "ZF Cost Rate";
    begin
        // The cache is keyed by farm and production date, and holds the rate valid on that date.
        if not TempRateCache.Get(FarmCode, ProductionDate) then begin
            if not CostRate.FindRate(FarmCode, ProductionDate) then
                exit(false);
            TempRateCache := CostRate;
            TempRateCache."Starting Date" := ProductionDate;
            TempRateCache.Insert();
        end;
        MaterialRate := TempRateCache."Material Cost per Gram";
        MachineRate := TempRateCache."Machine Cost per Minute";
        exit(true);
    end;

    local procedure IsPostingDateAllowed(PostingDate: Date) Allowed: Boolean
    var
        GenJnlCheckLine: Codeunit "Gen. Jnl.-Check Line";
    begin
        if DateAllowedCache.Get(PostingDate, Allowed) then
            exit;
        Allowed := not GenJnlCheckLine.DateNotAllowed(PostingDate);
        DateAllowedCache.Add(PostingDate, Allowed);
    end;

    local procedure UtcDate(Value: DateTime) Result: Date
    begin
        // Format 9 is ISO 8601 in UTC, for example 2026-12-14T09:12:00Z.
        Evaluate(Result, CopyStr(Format(Value, 0, 9), 1, 10), 9);
    end;

    local procedure ReadSetup()
    begin
        if SetupRead then
            exit;
        Setup.Get();
        GLSetup.Get();
        SetupRead := true;
    end;

    local procedure Fail(var ErrorText: Text; Message: Text): Boolean
    begin
        ErrorText := Message;
        exit(false);
    end;
}
