/// <summary>
/// Creates everything the tests need. Nothing depends on the demo data of the company.
/// </summary>
codeunit 50401 "ZF Test Library"
{
    var
        SoldAccountTok: Label 'ZFT-COGS', Locked = true;
        MarketingAccountTok: Label 'ZFT-MKT', Locked = true;
        ResearchAccountTok: Label 'ZFT-RND', Locked = true;
        MaterialAccountTok: Label 'ZFT-MAT', Locked = true;
        MachineAccountTok: Label 'ZFT-MACH', Locked = true;
        FarmDimensionTok: Label 'ZFTFARM', Locked = true;
        PurposeDimensionTok: Label 'ZFTPURPOSE', Locked = true;
        SourceCodeTok: Label 'ZFTPAIR', Locked = true;

    procedure Initialize()
    var
        Setup: Record "ZF Setup";
        GLSetup: Record "General Ledger Setup";
        UserSetup: Record "User Setup";
        PrintEvent: Record "ZF Print Event";
    begin
        // Events left over by anything else must not be picked up by the runs of a test.
        PrintEvent.SetRange(Status, PrintEvent.Status::New);
        PrintEvent.DeleteAll();

        GLSetup.Get();
        GLSetup."Allow Posting From" := 0D;
        GLSetup."Allow Posting To" := 0D;
        GLSetup.Modify();
        if UserSetup.Get(UserId()) then begin
            UserSetup."Allow Posting From" := 0D;
            UserSetup."Allow Posting To" := 0D;
            UserSetup.Modify();
        end;

        CreateGLAccount(SoldAccountTok, true);
        CreateGLAccount(MarketingAccountTok, true);
        CreateGLAccount(ResearchAccountTok, true);
        CreateGLAccount(MaterialAccountTok, false);
        CreateGLAccount(MachineAccountTok, true);
        CreateSourceCode();
        CreateDimension(FarmDimensionTok);
        CreateDimension(PurposeDimensionTok);

        Setup.GetOrCreate();
        Setup."Material Applied Account" := MaterialAccountTok;
        Setup."Machine Applied Account" := MachineAccountTok;
        Setup."Source Code" := SourceCodeTok;
        Setup."Farm Dimension Code" := FarmDimensionTok;
        Setup."Purpose Dimension Code" := PurposeDimensionTok;
        Setup."G/L Granularity" := Setup."G/L Granularity"::"Per Pair";
        Setup."Events per Transaction" := 500;
        Setup."Max. Attempts" := 3;
        Setup.Modify();

        CreateFarm('HAM', 'Hamburg');
        CreateFarm('AUS', 'Austin');
        CreatePurpose('SOLD', SoldAccountTok);
        CreatePurpose('MARKETING', MarketingAccountTok);
        CreatePurpose('R&D', ResearchAccountTok);

        DeleteRates();
        CreateRate('HAM', Today() - 365, 0.04, 0.05);
        CreateRate('AUS', Today() - 365, 0.05, 0.06);
    end;

    procedure SetGranularity(Granularity: Enum "ZF G/L Granularity"; EventsPerTransaction: Integer)
    var
        Setup: Record "ZF Setup";
    begin
        Setup.Get();
        Setup."G/L Granularity" := Granularity;
        Setup."Events per Transaction" := EventsPerTransaction;
        Setup.Modify();
    end;

    procedure SetMaxAttempts(MaxAttempts: Integer)
    var
        Setup: Record "ZF Setup";
    begin
        Setup.Get();
        Setup."Max. Attempts" := MaxAttempts;
        Setup.Modify();
    end;

    /// <summary>
    /// The sample event of the brief: 245.5 g and 118 minutes, produced yesterday.
    /// </summary>
    procedure ReceiveEvent(var PrintEvent: Record "ZF Print Event"; Farm: Text; Purpose: Text): Boolean
    begin
        exit(ReceiveEvent(PrintEvent, NewPairId(), Farm, Purpose, 245.5, 118, CreateDateTime(Today() - 1, 120000T)));
    end;

    procedure ReceiveEvent(var PrintEvent: Record "ZF Print Event"; PairId: Text; Farm: Text; Purpose: Text; Grams: Decimal; Minutes: Decimal; ProducedAt: DateTime): Boolean
    var
        EventIntake: Codeunit "ZF Event Intake";
    begin
        Clear(PrintEvent);
        PrintEvent."Event ID" := CopyStr(NewEventId(), 1, MaxStrLen(PrintEvent."Event ID"));
        PrintEvent."Pair ID" := CopyStr(PairId, 1, MaxStrLen(PrintEvent."Pair ID"));
        PrintEvent."Design ID" := 'D-7781';
        PrintEvent.Size := '42';
        PrintEvent.Farm := CopyStr(Farm, 1, MaxStrLen(PrintEvent.Farm));
        PrintEvent.Purpose := CopyStr(Purpose, 1, MaxStrLen(PrintEvent.Purpose));
        PrintEvent."Material Grams" := Grams;
        PrintEvent."Print Minutes" := Minutes;
        PrintEvent."Produced At" := ProducedAt;
        exit(EventIntake.Receive(PrintEvent));
    end;

    procedure NewEventId(): Text
    begin
        exit('evt-' + DelChr(Format(CreateGuid()), '=', '{}-'));
    end;

    procedure NewPairId(): Text
    begin
        exit('P-' + CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 16));
    end;

    procedure GLAmount(DocumentNo: Code[20]; AccountNo: Code[20]): Decimal
    var
        GLEntry: Record "G/L Entry";
    begin
        GLEntry.SetRange("Document No.", DocumentNo);
        GLEntry.SetRange("G/L Account No.", AccountNo);
        GLEntry.CalcSums(Amount);
        exit(GLEntry.Amount);
    end;

    procedure GLEntryCount(DocumentNo: Code[20]): Integer
    var
        GLEntry: Record "G/L Entry";
    begin
        GLEntry.SetRange("Document No.", DocumentNo);
        exit(GLEntry.Count());
    end;

    procedure CreateRate(FarmCode: Code[10]; StartingDate: Date; MaterialRate: Decimal; MachineRate: Decimal)
    var
        CostRate: Record "ZF Cost Rate";
    begin
        CostRate.Init();
        CostRate."Farm Code" := FarmCode;
        CostRate."Starting Date" := StartingDate;
        CostRate."Material Cost per Gram" := MaterialRate;
        CostRate."Machine Cost per Minute" := MachineRate;
        CostRate.Insert();
    end;

    procedure DeleteRates()
    var
        CostRate: Record "ZF Cost Rate";
    begin
        CostRate.DeleteAll();
    end;

    procedure BlockGLAccount(AccountNo: Code[20])
    var
        GLAccount: Record "G/L Account";
    begin
        GLAccount.Get(AccountNo);
        GLAccount.Blocked := true;
        GLAccount.Modify();
    end;

    procedure SoldAccount(): Code[20]
    begin
        exit(SoldAccountTok);
    end;

    procedure MarketingAccount(): Code[20]
    begin
        exit(MarketingAccountTok);
    end;

    procedure ResearchAccount(): Code[20]
    begin
        exit(ResearchAccountTok);
    end;

    procedure MaterialAccount(): Code[20]
    begin
        exit(MaterialAccountTok);
    end;

    procedure MachineAccount(): Code[20]
    begin
        exit(MachineAccountTok);
    end;

    procedure FarmDimension(): Code[20]
    begin
        exit(FarmDimensionTok);
    end;

    procedure PurposeDimension(): Code[20]
    begin
        exit(PurposeDimensionTok);
    end;

    local procedure CreateGLAccount(AccountNo: Code[20]; IncomeStatement: Boolean)
    var
        GLAccount: Record "G/L Account";
    begin
        if GLAccount.Get(AccountNo) then begin
            GLAccount.Blocked := false;
            GLAccount.Modify();
            exit;
        end;
        GLAccount.Init();
        GLAccount."No." := AccountNo;
        GLAccount.Name := AccountNo;
        GLAccount."Account Type" := GLAccount."Account Type"::Posting;
        if IncomeStatement then
            GLAccount."Income/Balance" := GLAccount."Income/Balance"::"Income Statement"
        else
            GLAccount."Income/Balance" := GLAccount."Income/Balance"::"Balance Sheet";
        GLAccount."Direct Posting" := true;
        GLAccount.Insert();
    end;

    local procedure CreateSourceCode()
    var
        SourceCode: Record "Source Code";
    begin
        if SourceCode.Get(SourceCodeTok) then
            exit;
        SourceCode.Init();
        SourceCode.Code := SourceCodeTok;
        SourceCode.Description := 'Printed pair costing tests';
        SourceCode.Insert();
    end;

    local procedure CreateDimension(DimensionCode: Code[20])
    var
        Dimension: Record Dimension;
    begin
        if Dimension.Get(DimensionCode) then
            exit;
        Dimension.Init();
        Dimension.Validate(Code, DimensionCode);
        Dimension.Name := DimensionCode;
        Dimension.Insert(true);
    end;

    local procedure CreateDimensionValue(DimensionCode: Code[20]; ValueCode: Code[20])
    var
        DimensionValue: Record "Dimension Value";
    begin
        if DimensionValue.Get(DimensionCode, ValueCode) then
            exit;
        DimensionValue.Init();
        DimensionValue.Validate("Dimension Code", DimensionCode);
        DimensionValue.Validate(Code, ValueCode);
        DimensionValue.Name := ValueCode;
        DimensionValue.Insert(true);
    end;

    local procedure CreateFarm(FarmCode: Code[10]; FarmName: Text[100])
    var
        Farm: Record "ZF Farm";
    begin
        CreateDimensionValue(FarmDimensionTok, FarmCode);
        if Farm.Get(FarmCode) then
            Farm.Delete();
        Farm.Init();
        Farm.Code := FarmCode;
        Farm.Name := FarmName;
        Farm."Dimension Value Code" := FarmCode;
        Farm.Insert();
    end;

    local procedure CreatePurpose(PurposeCode: Code[20]; DebitAccountNo: Code[20])
    var
        PrintPurpose: Record "ZF Print Purpose";
    begin
        CreateDimensionValue(PurposeDimensionTok, PurposeCode);
        if PrintPurpose.Get(PurposeCode) then
            PrintPurpose.Delete();
        PrintPurpose.Init();
        PrintPurpose.Code := PurposeCode;
        PrintPurpose.Description := PurposeCode;
        PrintPurpose."Debit Account No." := DebitAccountNo;
        PrintPurpose."Dimension Value Code" := PurposeCode;
        PrintPurpose.Insert();
    end;
}
