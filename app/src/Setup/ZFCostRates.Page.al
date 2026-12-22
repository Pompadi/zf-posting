page 50104 "ZF Cost Rates"
{
    Caption = 'Pair Cost Rates';
    PageType = List;
    SourceTable = "ZF Cost Rate";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Rates)
            {
                field("Farm Code"; Rec."Farm Code") { }
                field("Starting Date"; Rec."Starting Date") { }
                field("Material Cost per Gram"; Rec."Material Cost per Gram") { }
                field("Machine Cost per Minute"; Rec."Machine Cost per Minute") { }
            }
        }
    }
}
