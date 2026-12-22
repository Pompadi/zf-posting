page 50111 "ZF Processing Runs Part"
{
    Caption = 'Last Processing Runs';
    PageType = ListPart;
    SourceTable = "ZF Processing Run";
    SourceTableView = sorting("Entry No.") order(descending);
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Runs)
            {
                field("Started At"; Rec."Started At") { }
                field("G/L Granularity"; Rec."G/L Granularity") { }
                field(Events; Rec.Events) { }
                field(Errors; Rec.Errors) { }
                field("Duration (ms)"; Rec."Duration (ms)") { }
                field("Pairs per Second"; Rec."Pairs per Second")
                {
                    Style = Strong;
                }
                field("SQL Statements"; Rec."SQL Statements") { }
                field("G/L Entries"; Rec."G/L Entries") { }
            }
        }
    }
}
