page 50107 "ZF Processing Runs"
{
    Caption = 'Pair Processing Runs';
    PageType = List;
    SourceTable = "ZF Processing Run";
    SourceTableView = sorting("Entry No.") order(descending);
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Runs)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Started At"; Rec."Started At") { }
                field("G/L Granularity"; Rec."G/L Granularity") { }
                field("Events per Transaction"; Rec."Events per Transaction") { }
                field(Events; Rec.Events) { }
                field(Processed; Rec.Processed) { }
                field(Errors; Rec.Errors) { }
                field("Retries Pending"; Rec."Retries Pending") { }
                field("Duration (ms)"; Rec."Duration (ms)") { }
                field("Pairs per Second"; Rec."Pairs per Second") { }
                field("SQL Statements"; Rec."SQL Statements") { }
                field("SQL Rows Read"; Rec."SQL Rows Read") { }
                field("G/L Entries"; Rec."G/L Entries") { }
                field("Finished At"; Rec."Finished At") { }
            }
        }
    }
}
