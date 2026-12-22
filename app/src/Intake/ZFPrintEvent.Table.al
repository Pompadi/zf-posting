table 50104 "ZF Print Event"
{
    Caption = 'Printed Pair Event';
    DataClassification = CustomerContent;
    DrillDownPageId = "ZF Print Events";
    LookupPageId = "ZF Print Events";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the number of the event in the order it was received.';
            AutoIncrement = true;
            Editable = false;
        }
        // The fields 10..18 hold the event as Core sent it. Farm, purpose and size are
        // text on purpose: an unknown value is stored and reported, not rejected.
        field(10; "Event ID"; Text[50])
        {
            Caption = 'Event ID';
            ToolTip = 'Specifies the unique id of the event in Core.';
        }
        field(11; "Pair ID"; Text[50])
        {
            Caption = 'Pair ID';
            ToolTip = 'Specifies the id of the printed pair.';
        }
        field(12; "Design ID"; Text[50])
        {
            Caption = 'Design ID';
            ToolTip = 'Specifies the design that was printed.';
        }
        field(13; Size; Text[20])
        {
            Caption = 'Size';
            ToolTip = 'Specifies the size that was printed.';
        }
        field(14; Farm; Text[30])
        {
            Caption = 'Farm';
            ToolTip = 'Specifies the print farm as Core sent it.';
        }
        field(15; Purpose; Text[30])
        {
            Caption = 'Purpose';
            ToolTip = 'Specifies why the pair was printed, as Core sent it.';
        }
        field(16; "Material Grams"; Decimal)
        {
            Caption = 'Material (g)';
            ToolTip = 'Specifies the printing material used, in grams.';
            DecimalPlaces = 0 : 5;
        }
        field(17; "Print Minutes"; Decimal)
        {
            Caption = 'Printer Time (min)';
            ToolTip = 'Specifies the printer time used, in minutes.';
            DecimalPlaces = 0 : 5;
        }
        field(18; "Produced At"; DateTime)
        {
            Caption = 'Produced At';
            ToolTip = 'Specifies when the pair was finished.';
        }
        field(30; Status; Enum "ZF Event Status")
        {
            Caption = 'Status';
            ToolTip = 'Specifies whether the event is waiting, was costed and posted, or needs attention.';
            Editable = false;
        }
        field(31; "Error Message"; Text[500])
        {
            Caption = 'Error Message';
            ToolTip = 'Specifies why the event could not be processed.';
            Editable = false;
        }
        field(32; Attempts; Integer)
        {
            Caption = 'Attempts';
            ToolTip = 'Specifies how often processing failed with a technical error.';
            Editable = false;
        }
        field(33; "Duplicate Receipts"; Integer)
        {
            Caption = 'Duplicate Receipts';
            ToolTip = 'Specifies how often Core sent this event again. Repeated events are counted here and never processed twice.';
            Editable = false;
        }
        field(34; "Received At"; DateTime)
        {
            Caption = 'Received At';
            ToolTip = 'Specifies when the event was first received.';
            Editable = false;
        }
        field(35; "Processed At"; DateTime)
        {
            Caption = 'Processed At';
            ToolTip = 'Specifies when the event was processed.';
            Editable = false;
        }
        field(36; "Cost Entry No."; Integer)
        {
            Caption = 'Cost Entry No.';
            ToolTip = 'Specifies the pair cost entry that was created from this event.';
            TableRelation = "ZF Pair Cost Entry";
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(EventId; "Event ID")
        {
            Unique = true;
        }
        key(Status; Status, "Entry No.")
        {
            SumIndexFields = "Duplicate Receipts";
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Event ID", "Pair ID", Status) { }
    }

    procedure Reprocess()
    begin
        if Rec.Status <> Rec.Status::Error then
            exit;
        Rec.Status := Rec.Status::New;
        Rec.Attempts := 0;
        Rec."Error Message" := '';
        Rec.Modify(true);
    end;
}
