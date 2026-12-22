page 50109 "ZF Activities"
{
    Caption = 'Printed Pairs';
    PageType = CardPart;
    SourceTable = "ZF Cue";
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            cuegroup(Intake)
            {
                Caption = 'Events from Core';

                field("New Events"; Rec."New Events")
                {
                    DrillDownPageId = "ZF Print Events";
                }
                field("Events in Error"; Rec."Events in Error")
                {
                    DrillDownPageId = "ZF Print Events";
                    StyleExpr = ErrorStyle;
                }
                field("Processed Events"; Rec."Processed Events")
                {
                    DrillDownPageId = "ZF Print Events";
                }
                field("Duplicate Receipts"; Rec."Duplicate Receipts")
                {
                    DrillDownPageId = "ZF Print Events";
                }
            }
            cuegroup(Today)
            {
                Caption = 'Produced Today';

                field("Pairs Today"; Rec."Pairs Today")
                {
                    DrillDownPageId = "ZF Pair Cost Entries";
                }
                field("Cost Today"; Rec."Cost Today")
                {
                    DrillDownPageId = "ZF Pair Cost Entries";
                }
            }
        }
    }

    var
        ErrorStyle: Text;

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
        Rec.SetRange("Date Filter", Today());
    end;

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("Events in Error");
        if Rec."Events in Error" > 0 then
            ErrorStyle := Format(PageStyle::Unfavorable)
        else
            ErrorStyle := Format(PageStyle::Favorable);
    end;
}
