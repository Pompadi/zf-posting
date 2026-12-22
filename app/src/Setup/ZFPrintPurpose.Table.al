table 50102 "ZF Print Purpose"
{
    Caption = 'Print Purpose';
    DataClassification = CustomerContent;
    DrillDownPageId = "ZF Print Purposes";
    LookupPageId = "ZF Print Purposes";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            ToolTip = 'Specifies the purpose exactly as Core sends it, for example SOLD. Upper and lower case do not matter.';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
            ToolTip = 'Specifies what this purpose means.';
        }
        field(3; "Debit Account No."; Code[20])
        {
            Caption = 'Debit Account No.';
            ToolTip = 'Specifies the G/L account that is debited with the cost of pairs printed for this purpose.';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true), Blocked = const(false));
        }
        field(4; "Dimension Value Code"; Code[20])
        {
            Caption = 'Dimension Value Code';
            ToolTip = 'Specifies the value of the purpose dimension that is posted with pairs of this purpose.';
        }
        field(10; "Date Filter"; Date)
        {
            Caption = 'Date Filter';
            FieldClass = FlowFilter;
        }
        field(11; Pairs; Integer)
        {
            Caption = 'Pairs';
            ToolTip = 'Specifies the number of costed pairs of this purpose within the date filter.';
            FieldClass = FlowField;
            CalcFormula = count("ZF Pair Cost Entry" where("Purpose Code" = field("Code"), "Posting Date" = field("Date Filter")));
            Editable = false;
        }
        field(12; "Total Cost"; Decimal)
        {
            Caption = 'Total Cost';
            ToolTip = 'Specifies the cost of the pairs of this purpose within the date filter.';
            FieldClass = FlowField;
            CalcFormula = sum("ZF Pair Cost Entry"."Total Cost" where("Purpose Code" = field("Code"), "Posting Date" = field("Date Filter")));
            AutoFormatType = 1;
            AutoFormatExpression = '';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Code", Description) { }
    }
}
