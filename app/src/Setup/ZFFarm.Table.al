table 50101 "ZF Farm"
{
    Caption = 'Print Farm';
    DataClassification = CustomerContent;
    DrillDownPageId = "ZF Farms";
    LookupPageId = "ZF Farms";

    fields
    {
        field(1; "Code"; Code[10])
        {
            Caption = 'Code';
            ToolTip = 'Specifies the farm code exactly as Core sends it, for example HAM.';
            NotBlank = true;
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the print farm.';
        }
        field(3; "Dimension Value Code"; Code[20])
        {
            Caption = 'Dimension Value Code';
            ToolTip = 'Specifies the value of the farm dimension that is posted with pairs from this farm.';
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
        fieldgroup(DropDown; "Code", Name) { }
    }
}
