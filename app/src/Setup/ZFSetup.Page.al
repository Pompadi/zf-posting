page 50101 "ZF Setup"
{
    Caption = 'Printed Pair Costing Setup';
    PageType = Card;
    SourceTable = "ZF Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Posting)
            {
                Caption = 'Posting';

                field("Material Applied Account"; Rec."Material Applied Account") { }
                field("Machine Applied Account"; Rec."Machine Applied Account") { }
                field("Source Code"; Rec."Source Code") { }
                field("Farm Dimension Code"; Rec."Farm Dimension Code") { }
                field("Purpose Dimension Code"; Rec."Purpose Dimension Code") { }
            }
            group(Processing)
            {
                Caption = 'Background Processing';

                field("G/L Granularity"; Rec."G/L Granularity") { }
                field("Events per Transaction"; Rec."Events per Transaction")
                {
                    Enabled = Rec."G/L Granularity" = Rec."G/L Granularity"::Summarized;
                }
                field("Max. Attempts"; Rec."Max. Attempts") { }
                field(BackgroundJobScheduled; BackgroundJobScheduled)
                {
                    Caption = 'Background Job Scheduled';
                    ToolTip = 'Specifies whether a job queue entry exists that processes new events every minute.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ScheduleJob)
            {
                Caption = 'Schedule Background Job';
                ToolTip = 'Create the job queue entry that processes new events every minute.';
                Image = Timesheet;

                trigger OnAction()
                var
                    ProcessEventsJob: Codeunit "ZF Process Events Job";
                begin
                    ProcessEventsJob.Schedule();
                    BackgroundJobScheduled := ProcessEventsJob.IsScheduled();
                end;
            }
            action(DetailedPreset)
            {
                Caption = 'Use Detailed Posting';
                ToolTip = 'Post one G/L document for every pair.';
                Image = ShowList;

                trigger OnAction()
                begin
                    Rec.ApplyDetailedPreset();
                    Rec.Modify(true);
                end;
            }
            action(SummarizedPreset)
            {
                Caption = 'Use Summarized Posting';
                ToolTip = 'Post one G/L document per run, posting date, farm and purpose. The cost of every pair stays visible in the pair cost entries.';
                Image = CollapseDepositLines;

                trigger OnAction()
                begin
                    Rec.ApplySummarizedPreset();
                    Rec.Modify(true);
                end;
            }
        }
        area(Navigation)
        {
            action(Farms)
            {
                Caption = 'Print Farms';
                ToolTip = 'Set up the print farms.';
                Image = Warehouse;
                RunObject = page "ZF Farms";
            }
            action(Purposes)
            {
                Caption = 'Print Purposes';
                ToolTip = 'Set up the purposes and the account each one is posted to.';
                Image = Category;
                RunObject = page "ZF Print Purposes";
            }
            action(Rates)
            {
                Caption = 'Cost Rates';
                ToolTip = 'Maintain the cost per gram and per minute for each farm.';
                Image = Costs;
                RunObject = page "ZF Cost Rates";
            }
        }
        area(Promoted)
        {
            actionref(ScheduleJob_Promoted; ScheduleJob) { }
            actionref(DetailedPreset_Promoted; DetailedPreset) { }
            actionref(SummarizedPreset_Promoted; SummarizedPreset) { }
        }
    }

    var
        BackgroundJobScheduled: Boolean;

    trigger OnOpenPage()
    var
        ProcessEventsJob: Codeunit "ZF Process Events Job";
    begin
        Rec.GetOrCreate();
        BackgroundJobScheduled := ProcessEventsJob.IsScheduled();
    end;
}
