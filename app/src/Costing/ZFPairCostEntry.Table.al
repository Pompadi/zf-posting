table 50105 "ZF Pair Cost Entry"
{
    Caption = 'Pair Cost Entry';
    DataClassification = CustomerContent;
    DrillDownPageId = "ZF Pair Cost Entries";
    LookupPageId = "ZF Pair Cost Entries";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the number of the entry.';
        }
        field(2; "Event ID"; Text[50])
        {
            Caption = 'Event ID';
            ToolTip = 'Specifies the Core event the entry was created from.';
        }
        field(3; "Pair ID"; Code[20])
        {
            Caption = 'Pair ID';
            ToolTip = 'Specifies the id of the printed pair.';
        }
        field(4; "Design ID"; Text[50])
        {
            Caption = 'Design ID';
            ToolTip = 'Specifies the design that was printed.';
        }
        field(5; Size; Text[20])
        {
            Caption = 'Size';
            ToolTip = 'Specifies the size that was printed.';
        }
        field(6; "Farm Code"; Code[10])
        {
            Caption = 'Farm Code';
            ToolTip = 'Specifies the print farm that made the pair.';
            TableRelation = "ZF Farm";
        }
        field(7; "Purpose Code"; Code[20])
        {
            Caption = 'Purpose Code';
            ToolTip = 'Specifies why the pair was printed.';
            TableRelation = "ZF Print Purpose";
        }
        field(8; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            ToolTip = 'Specifies the posting date, which is the UTC date the pair was finished.';
        }
        field(9; "Produced At"; DateTime)
        {
            Caption = 'Produced At';
            ToolTip = 'Specifies when the pair was finished.';
        }
        field(10; "Material Grams"; Decimal)
        {
            Caption = 'Material (g)';
            ToolTip = 'Specifies the printing material used, in grams.';
            DecimalPlaces = 0 : 5;
        }
        field(11; "Print Minutes"; Decimal)
        {
            Caption = 'Printer Time (min)';
            ToolTip = 'Specifies the printer time used, in minutes.';
            DecimalPlaces = 0 : 5;
        }
        field(12; "Material Cost per Gram"; Decimal)
        {
            Caption = 'Material Cost per Gram';
            ToolTip = 'Specifies the rate that was used for the material cost.';
            DecimalPlaces = 2 : 5;
            AutoFormatType = 2;
            AutoFormatExpression = '';
        }
        field(13; "Machine Cost per Minute"; Decimal)
        {
            Caption = 'Machine Cost per Minute';
            ToolTip = 'Specifies the rate that was used for the printer time cost.';
            DecimalPlaces = 2 : 5;
            AutoFormatType = 2;
            AutoFormatExpression = '';
        }
        field(14; "Material Cost"; Decimal)
        {
            Caption = 'Material Cost';
            ToolTip = 'Specifies the material cost of the pair.';
            AutoFormatType = 1;
            AutoFormatExpression = '';
        }
        field(15; "Machine Cost"; Decimal)
        {
            Caption = 'Machine Cost';
            ToolTip = 'Specifies the printer time cost of the pair.';
            AutoFormatType = 1;
            AutoFormatExpression = '';
        }
        field(16; "Total Cost"; Decimal)
        {
            Caption = 'Total Cost';
            ToolTip = 'Specifies the total cost of the pair.';
            AutoFormatType = 1;
            AutoFormatExpression = '';
        }
        field(20; "G/L Document No."; Code[20])
        {
            Caption = 'G/L Document No.';
            ToolTip = 'Specifies the document number of the G/L entries that contain the cost of this pair.';
        }
        field(21; "Processing Run No."; Integer)
        {
            Caption = 'Processing Run No.';
            ToolTip = 'Specifies the processing run that created the entry.';
            TableRelation = "ZF Processing Run";
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Pair; "Pair ID")
        {
            Unique = true;
        }
        key(Purpose; "Purpose Code", "Posting Date")
        {
            SumIndexFields = "Total Cost";
        }
        key(Document; "G/L Document No.", "Posting Date") { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Entry No.", "Pair ID", "Purpose Code", "Total Cost") { }
    }

    procedure GetNextEntryNo(): Integer
    var
        PairCostEntry: Record "ZF Pair Cost Entry";
    begin
        PairCostEntry.LockTable();
        if PairCostEntry.FindLast() then
            exit(PairCostEntry."Entry No." + 1);
        exit(1);
    end;

    procedure ShowGLEntries()
    var
        GLEntry: Record "G/L Entry";
    begin
        GLEntry.SetCurrentKey("Document No.", "Posting Date");
        GLEntry.SetRange("Document No.", Rec."G/L Document No.");
        GLEntry.SetRange("Posting Date", Rec."Posting Date");
        Page.Run(Page::"General Ledger Entries", GLEntry);
    end;
}
