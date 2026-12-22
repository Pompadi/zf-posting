page 50110 "ZF Purpose Cost Part"
{
    Caption = 'Cost by Purpose, Produced Today';
    PageType = ListPart;
    SourceTable = "ZF Print Purpose";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Purposes)
            {
                field("Code"; Rec."Code") { }
                field(Description; Rec.Description) { }
                field("Debit Account No."; Rec."Debit Account No.") { }
                field(Pairs; Rec.Pairs) { }
                field("Total Cost"; Rec."Total Cost") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", Today());
    end;
}
