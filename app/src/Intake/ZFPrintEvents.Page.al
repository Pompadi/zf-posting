page 50105 "ZF Print Events"
{
    Caption = 'Printed Pair Events';
    PageType = List;
    SourceTable = "ZF Print Event";
    SourceTableView = sorting("Entry No.") order(descending);
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Events)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Event ID"; Rec."Event ID") { }
                field(Status; Rec.Status)
                {
                    StyleExpr = StatusStyle;
                }
                field("Error Message"; Rec."Error Message")
                {
                    Style = Attention;
                }
                field("Pair ID"; Rec."Pair ID") { }
                field("Design ID"; Rec."Design ID") { }
                field(Size; Rec.Size) { }
                field(Farm; Rec.Farm) { }
                field(Purpose; Rec.Purpose) { }
                field("Material Grams"; Rec."Material Grams") { }
                field("Print Minutes"; Rec."Print Minutes") { }
                field("Produced At"; Rec."Produced At") { }
                field("Received At"; Rec."Received At") { }
                field("Processed At"; Rec."Processed At") { }
                field("Duplicate Receipts"; Rec."Duplicate Receipts") { }
                field(Attempts; Rec.Attempts) { }
                field("Cost Entry No."; Rec."Cost Entry No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Reprocess)
            {
                Caption = 'Reprocess';
                ToolTip = 'Set the selected events with an error back to New, so the next background run processes them again. Use this after you have fixed the cause, for example a missing cost rate.';
                Image = Refresh;

                trigger OnAction()
                var
                    PrintEvent: Record "ZF Print Event";
                begin
                    CurrPage.SetSelectionFilter(PrintEvent);
                    if PrintEvent.FindSet(true) then
                        repeat
                            PrintEvent.Reprocess();
                        until PrintEvent.Next() = 0;
                    CurrPage.Update(false);
                end;
            }
            action(ProcessNow)
            {
                Caption = 'Process Now';
                ToolTip = 'Process all new events now, without waiting for the background job.';
                Image = Start;

                trigger OnAction()
                var
                    EventProcessor: Codeunit "ZF Event Processor";
                begin
                    EventProcessor.ProcessPending();
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(CostEntry)
            {
                Caption = 'Pair Cost Entry';
                ToolTip = 'Open the cost entry that was created from the event.';
                Image = LedgerEntries;
                Enabled = Rec."Cost Entry No." <> 0;
                RunObject = page "ZF Pair Cost Entries";
                RunPageLink = "Entry No." = field("Cost Entry No.");
            }
        }
        area(Promoted)
        {
            actionref(Reprocess_Promoted; Reprocess) { }
            actionref(ProcessNow_Promoted; ProcessNow) { }
            actionref(CostEntry_Promoted; CostEntry) { }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Error:
                StatusStyle := Format(PageStyle::Unfavorable);
            Rec.Status::Processed:
                StatusStyle := Format(PageStyle::Favorable);
            else
                StatusStyle := Format(PageStyle::Standard);
        end;
    end;
}
