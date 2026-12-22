table 50107 "ZF Cue"
{
    Caption = 'Pair Costing Cue';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; "New Events"; Integer)
        {
            Caption = 'Waiting';
            ToolTip = 'Specifies the number of events that wait for background processing.';
            FieldClass = FlowField;
            CalcFormula = count("ZF Print Event" where(Status = const(New)));
            Editable = false;
        }
        field(11; "Events in Error"; Integer)
        {
            Caption = 'Errors';
            ToolTip = 'Specifies the number of events that could not be processed and need attention.';
            FieldClass = FlowField;
            CalcFormula = count("ZF Print Event" where(Status = const(Error)));
            Editable = false;
        }
        field(12; "Processed Events"; Integer)
        {
            Caption = 'Processed';
            ToolTip = 'Specifies the number of events that were costed and posted.';
            FieldClass = FlowField;
            CalcFormula = count("ZF Print Event" where(Status = const(Processed)));
            Editable = false;
        }
        field(13; "Duplicate Receipts"; Integer)
        {
            Caption = 'Duplicates Ignored';
            ToolTip = 'Specifies how often Core sent an event again. These repeats were not processed.';
            FieldClass = FlowField;
            CalcFormula = sum("ZF Print Event"."Duplicate Receipts");
            Editable = false;
        }
        field(20; "Date Filter"; Date)
        {
            Caption = 'Date Filter';
            FieldClass = FlowFilter;
        }
        field(21; "Pairs Today"; Integer)
        {
            Caption = 'Pairs Today';
            ToolTip = 'Specifies the number of costed pairs that were produced today.';
            FieldClass = FlowField;
            CalcFormula = count("ZF Pair Cost Entry" where("Posting Date" = field("Date Filter")));
            Editable = false;
        }
        field(22; "Cost Today"; Decimal)
        {
            Caption = 'Cost Today';
            ToolTip = 'Specifies the cost of the pairs that were produced today.';
            FieldClass = FlowField;
            CalcFormula = sum("ZF Pair Cost Entry"."Total Cost" where("Posting Date" = field("Date Filter")));
            AutoFormatType = 1;
            AutoFormatExpression = '';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
