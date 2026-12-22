table 50103 "ZF Cost Rate"
{
    Caption = 'Pair Cost Rate';
    DataClassification = CustomerContent;
    DrillDownPageId = "ZF Cost Rates";
    LookupPageId = "ZF Cost Rates";

    fields
    {
        field(1; "Farm Code"; Code[10])
        {
            Caption = 'Farm Code';
            ToolTip = 'Specifies the print farm the rates apply to.';
            TableRelation = "ZF Farm";
            NotBlank = true;
        }
        field(2; "Starting Date"; Date)
        {
            Caption = 'Starting Date';
            ToolTip = 'Specifies the first production date the rates apply to. They stay valid until a later starting date exists for the farm.';
            NotBlank = true;
        }
        field(10; "Material Cost per Gram"; Decimal)
        {
            Caption = 'Material Cost per Gram';
            ToolTip = 'Specifies the standard cost of one gram of printing material, in local currency.';
            DecimalPlaces = 2 : 5;
            MinValue = 0;
            AutoFormatType = 2;
            AutoFormatExpression = '';
        }
        field(11; "Machine Cost per Minute"; Decimal)
        {
            Caption = 'Machine Cost per Minute';
            ToolTip = 'Specifies the standard cost of one minute of printer time, in local currency.';
            DecimalPlaces = 2 : 5;
            MinValue = 0;
            AutoFormatType = 2;
            AutoFormatExpression = '';
        }
    }

    keys
    {
        key(PK; "Farm Code", "Starting Date")
        {
            Clustered = true;
        }
    }

    procedure FindRate(FarmCode: Code[10]; ProductionDate: Date): Boolean
    begin
        Rec.Reset();
        Rec.SetRange("Farm Code", FarmCode);
        Rec.SetRange("Starting Date", 0D, ProductionDate);
        exit(Rec.FindLast());
    end;
}
