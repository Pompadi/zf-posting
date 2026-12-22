page 50103 "ZF Print Purposes"
{
    Caption = 'Print Purposes';
    PageType = List;
    SourceTable = "ZF Print Purpose";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Purposes)
            {
                field("Code"; Rec."Code") { }
                field(Description; Rec.Description) { }
                field("Debit Account No."; Rec."Debit Account No.") { }
                field("Dimension Value Code"; Rec."Dimension Value Code") { }
                field(Pairs; Rec.Pairs) { }
                field("Total Cost"; Rec."Total Cost") { }
            }
        }
    }
}
