page 50106 "ZF Pair Cost Entries"
{
    Caption = 'Pair Cost Entries';
    PageType = List;
    SourceTable = "ZF Pair Cost Entry";
    SourceTableView = sorting("Entry No.") order(descending);
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Posting Date"; Rec."Posting Date") { }
                field("Pair ID"; Rec."Pair ID") { }
                field("Design ID"; Rec."Design ID") { }
                field(Size; Rec.Size) { }
                field("Farm Code"; Rec."Farm Code") { }
                field("Purpose Code"; Rec."Purpose Code") { }
                field("Material Grams"; Rec."Material Grams") { }
                field("Material Cost per Gram"; Rec."Material Cost per Gram") { }
                field("Material Cost"; Rec."Material Cost") { }
                field("Print Minutes"; Rec."Print Minutes") { }
                field("Machine Cost per Minute"; Rec."Machine Cost per Minute") { }
                field("Machine Cost"; Rec."Machine Cost") { }
                field("Total Cost"; Rec."Total Cost")
                {
                    Style = Strong;
                }
                field("G/L Document No."; Rec."G/L Document No.")
                {
                    trigger OnDrillDown()
                    begin
                        Rec.ShowGLEntries();
                    end;
                }
                field("Event ID"; Rec."Event ID") { }
                field("Produced At"; Rec."Produced At") { }
                field("Processing Run No."; Rec."Processing Run No.") { }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(GLEntries)
            {
                Caption = 'G/L Entries';
                ToolTip = 'Show the G/L entries that contain the cost of this pair.';
                Image = GLRegisters;

                trigger OnAction()
                begin
                    Rec.ShowGLEntries();
                end;
            }
        }
        area(Promoted)
        {
            actionref(GLEntries_Promoted; GLEntries) { }
        }
    }
}
