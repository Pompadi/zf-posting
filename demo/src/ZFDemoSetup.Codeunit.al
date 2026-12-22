/// <summary>
/// Creates example setup: accounts, dimensions, the two farms, the three purposes and rates.
/// It only adds what is missing and never changes posted data.
/// </summary>
codeunit 50351 "ZF Demo Setup"
{
    var
        SoldAccountTok: Label 'ZF-COGS', Locked = true;
        MarketingAccountTok: Label 'ZF-MKT', Locked = true;
        ResearchAccountTok: Label 'ZF-RND', Locked = true;
        MaterialAccountTok: Label 'ZF-MATAPPL', Locked = true;
        MachineAccountTok: Label 'ZF-MACHAPPL', Locked = true;
        FarmDimensionTok: Label 'FARM', Locked = true;
        PurposeDimensionTok: Label 'PURPOSE', Locked = true;
        SourceCodeTok: Label 'PAIRCOST', Locked = true;
        SoldAccountNameLbl: Label 'Cost of Goods Sold, Printed Pairs';
        MarketingAccountNameLbl: Label 'Marketing Samples, Printed Pairs';
        ResearchAccountNameLbl: Label 'R&D Test Prints';
        MaterialAccountNameLbl: Label 'Printing Material Applied';
        MachineAccountNameLbl: Label 'Printer Cost Applied';
        SourceCodeDescriptionLbl: Label 'Printed pair costing';
        FarmDimensionNameLbl: Label 'Print Farm';
        PurposeDimensionNameLbl: Label 'Print Purpose';
        SoldLbl: Label 'Goes to a customer';
        MarketingLbl: Label 'Samples and influencers';
        ResearchLbl: Label 'Tests';

    procedure IsSetupComplete(): Boolean
    var
        Setup: Record "ZF Setup";
        Farm: Record "ZF Farm";
        PrintPurpose: Record "ZF Print Purpose";
        CostRate: Record "ZF Cost Rate";
    begin
        if not Setup.Get() then
            exit(false);
        if (Setup."Material Applied Account" = '') or (Setup."Machine Applied Account" = '') then
            exit(false);
        exit(not (Farm.IsEmpty() or PrintPurpose.IsEmpty() or CostRate.IsEmpty()));
    end;

    procedure CreateSetup()
    var
        Setup: Record "ZF Setup";
    begin
        CreateGLAccount(SoldAccountTok, SoldAccountNameLbl, true);
        CreateGLAccount(MarketingAccountTok, MarketingAccountNameLbl, true);
        CreateGLAccount(ResearchAccountTok, ResearchAccountNameLbl, true);
        CreateGLAccount(MaterialAccountTok, MaterialAccountNameLbl, false);
        CreateGLAccount(MachineAccountTok, MachineAccountNameLbl, true);
        CreateSourceCode();
        CreateDimension(FarmDimensionTok, FarmDimensionNameLbl);
        CreateDimension(PurposeDimensionTok, PurposeDimensionNameLbl);

        Setup.GetOrCreate();
        if Setup."Material Applied Account" = '' then
            Setup."Material Applied Account" := MaterialAccountTok;
        if Setup."Machine Applied Account" = '' then
            Setup."Machine Applied Account" := MachineAccountTok;
        if Setup."Source Code" = '' then
            Setup."Source Code" := SourceCodeTok;
        if Setup."Farm Dimension Code" = '' then
            Setup."Farm Dimension Code" := FarmDimensionTok;
        if Setup."Purpose Dimension Code" = '' then
            Setup."Purpose Dimension Code" := PurposeDimensionTok;
        Setup.Modify(true);

        CreateFarm('HAM', 'Hamburg', Setup."Farm Dimension Code", 0.04, 0.05);
        CreateFarm('AUS', 'Austin', Setup."Farm Dimension Code", 0.05, 0.06);
        CreatePurpose('SOLD', SoldLbl, SoldAccountTok, Setup."Purpose Dimension Code");
        CreatePurpose('MARKETING', MarketingLbl, MarketingAccountTok, Setup."Purpose Dimension Code");
        CreatePurpose('R&D', ResearchLbl, ResearchAccountTok, Setup."Purpose Dimension Code");
    end;

    local procedure CreateGLAccount(AccountNo: Code[20]; AccountName: Text; IncomeStatement: Boolean)
    var
        GLAccount: Record "G/L Account";
    begin
        if GLAccount.Get(AccountNo) then
            exit;
        GLAccount.Init();
        GLAccount.Validate("No.", AccountNo);
        GLAccount.Validate(Name, CopyStr(AccountName, 1, MaxStrLen(GLAccount.Name)));
        GLAccount.Validate("Account Type", GLAccount."Account Type"::Posting);
        if IncomeStatement then
            GLAccount.Validate("Income/Balance", GLAccount."Income/Balance"::"Income Statement")
        else
            GLAccount.Validate("Income/Balance", GLAccount."Income/Balance"::"Balance Sheet");
        GLAccount.Validate("Direct Posting", true);
        GLAccount.Insert(true);
    end;

    local procedure CreateSourceCode()
    var
        SourceCode: Record "Source Code";
    begin
        if SourceCode.Get(SourceCodeTok) then
            exit;
        SourceCode.Init();
        SourceCode.Code := SourceCodeTok;
        SourceCode.Description := CopyStr(SourceCodeDescriptionLbl, 1, MaxStrLen(SourceCode.Description));
        SourceCode.Insert(true);
    end;

    local procedure CreateDimension(DimensionCode: Code[20]; DimensionName: Text)
    var
        Dimension: Record Dimension;
    begin
        if Dimension.Get(DimensionCode) then
            exit;
        Dimension.Init();
        Dimension.Validate(Code, DimensionCode);
        Dimension.Validate(Name, CopyStr(DimensionName, 1, MaxStrLen(Dimension.Name)));
        Dimension.Insert(true);
    end;

    local procedure CreateDimensionValue(DimensionCode: Code[20]; ValueCode: Code[20]; ValueName: Text)
    var
        DimensionValue: Record "Dimension Value";
    begin
        if (DimensionCode = '') or DimensionValue.Get(DimensionCode, ValueCode) then
            exit;
        DimensionValue.Init();
        DimensionValue.Validate("Dimension Code", DimensionCode);
        DimensionValue.Validate(Code, ValueCode);
        DimensionValue.Validate(Name, CopyStr(ValueName, 1, MaxStrLen(DimensionValue.Name)));
        DimensionValue.Insert(true);
    end;

    local procedure CreateFarm(FarmCode: Code[10]; FarmName: Text[100]; DimensionCode: Code[20]; MaterialRate: Decimal; MachineRate: Decimal)
    var
        Farm: Record "ZF Farm";
        CostRate: Record "ZF Cost Rate";
    begin
        CreateDimensionValue(DimensionCode, FarmCode, FarmName);
        if not Farm.Get(FarmCode) then begin
            Farm.Init();
            Farm.Code := FarmCode;
            Farm.Name := FarmName;
            if DimensionCode <> '' then
                Farm."Dimension Value Code" := FarmCode;
            Farm.Insert(true);
        end;

        CostRate.SetRange("Farm Code", FarmCode);
        if not CostRate.IsEmpty() then
            exit;
        CostRate.Init();
        CostRate."Farm Code" := FarmCode;
        CostRate."Starting Date" := CalcDate('<-CY>', Today());
        CostRate."Material Cost per Gram" := MaterialRate;
        CostRate."Machine Cost per Minute" := MachineRate;
        CostRate.Insert(true);
    end;

    local procedure CreatePurpose(PurposeCode: Code[20]; PurposeDescription: Text[100]; DebitAccountNo: Code[20]; DimensionCode: Code[20])
    var
        PrintPurpose: Record "ZF Print Purpose";
    begin
        CreateDimensionValue(DimensionCode, PurposeCode, PurposeDescription);
        if PrintPurpose.Get(PurposeCode) then
            exit;
        PrintPurpose.Init();
        PrintPurpose.Code := PurposeCode;
        PrintPurpose.Description := PurposeDescription;
        PrintPurpose."Debit Account No." := DebitAccountNo;
        if DimensionCode <> '' then
            PrintPurpose."Dimension Value Code" := PurposeCode;
        PrintPurpose.Insert(true);
    end;
}
