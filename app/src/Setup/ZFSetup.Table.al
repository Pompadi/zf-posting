table 50100 "ZF Setup"
{
    Caption = 'Printed Pair Costing Setup';
    DataClassification = CustomerContent;
    DrillDownPageId = "ZF Setup";
    LookupPageId = "ZF Setup";

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(10; "Material Applied Account"; Code[20])
        {
            Caption = 'Material Applied Account';
            ToolTip = 'Specifies the G/L account that is credited with the material cost of every printed pair.';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true), Blocked = const(false));
        }
        field(11; "Machine Applied Account"; Code[20])
        {
            Caption = 'Machine Cost Applied Account';
            ToolTip = 'Specifies the G/L account that is credited with the printer time cost of every printed pair.';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true), Blocked = const(false));
        }
        field(12; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            ToolTip = 'Specifies the source code that marks the G/L entries created by this extension.';
            TableRelation = "Source Code";
        }
        field(20; "Farm Dimension Code"; Code[20])
        {
            Caption = 'Farm Dimension Code';
            ToolTip = 'Specifies the dimension that carries the print farm on the G/L entries.';
            TableRelation = Dimension;
        }
        field(21; "Purpose Dimension Code"; Code[20])
        {
            Caption = 'Purpose Dimension Code';
            ToolTip = 'Specifies the dimension that carries the purpose of the pair on the G/L entries.';
            TableRelation = Dimension;
        }
        field(30; "G/L Granularity"; Enum "ZF G/L Granularity")
        {
            Caption = 'G/L Granularity';
            ToolTip = 'Specifies whether every pair gets its own G/L document, or whether a processing run posts one G/L document per posting date, farm and purpose. The cost of each pair is kept in the pair cost entries in both cases.';
        }
        field(31; "Events per Transaction"; Integer)
        {
            Caption = 'Events per Transaction';
            ToolTip = 'Specifies how many events a summarized run processes and posts in one database transaction.';
            MinValue = 1;
            InitValue = 500;
        }
        field(32; "Max. Attempts"; Integer)
        {
            Caption = 'Max. Attempts';
            ToolTip = 'Specifies how often an event is retried after a technical error, such as a lock timeout, before it is set to Error.';
            MinValue = 1;
            InitValue = 3;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    procedure GetOrCreate()
    begin
        if Rec.Get() then
            exit;
        Rec.Init();
        Rec."Primary Key" := '';
        Rec.Insert(true);
    end;

    procedure ApplyDetailedPreset()
    begin
        Rec.Validate("G/L Granularity", Rec."G/L Granularity"::"Per Pair");
    end;

    procedure ApplySummarizedPreset()
    begin
        Rec.Validate("G/L Granularity", Rec."G/L Granularity"::Summarized);
        if Rec."Events per Transaction" < 2 then
            Rec.Validate("Events per Transaction", 500);
    end;
}
