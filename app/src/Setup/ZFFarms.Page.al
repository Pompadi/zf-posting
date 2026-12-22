page 50102 "ZF Farms"
{
    Caption = 'Print Farms';
    PageType = List;
    SourceTable = "ZF Farm";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Farms)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field("Dimension Value Code"; Rec."Dimension Value Code") { }
            }
        }
    }
}
