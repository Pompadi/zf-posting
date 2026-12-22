page 50108 "ZF Pair Costing RC"
{
    Caption = 'Printed Pair Costing';
    PageType = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {
            part(Activities; "ZF Activities")
            {
            }
            part(PurposeCost; "ZF Purpose Cost Part")
            {
            }
            part(LastRuns; "ZF Processing Runs Part")
            {
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessNow)
            {
                Caption = 'Process Now';
                ToolTip = 'Process all new events now, without waiting for the background job.';
                Image = Start;
                RunObject = codeunit "ZF Event Processor";
            }
            action(PostingSetup)
            {
                Caption = 'Costing Setup';
                ToolTip = 'Switch between detailed and summarized posting, and set up accounts and dimensions.';
                Image = Setup;
                RunObject = page "ZF Setup";
            }
        }
        area(Embedding)
        {
            action(Events)
            {
                Caption = 'Events';
                ToolTip = 'View the events received from Core.';
                RunObject = page "ZF Print Events";
            }
            action(CostEntries)
            {
                Caption = 'Pair Cost Entries';
                ToolTip = 'View the cost of every printed pair.';
                RunObject = page "ZF Pair Cost Entries";
            }
            action(GLEntries)
            {
                Caption = 'G/L Entries';
                ToolTip = 'View the general ledger entries.';
                RunObject = page "General Ledger Entries";
            }
            action(ProcessingRuns)
            {
                Caption = 'Processing Runs';
                ToolTip = 'View the background runs with their throughput.';
                RunObject = page "ZF Processing Runs";
            }
        }
        area(Sections)
        {
            group(SetupGroup)
            {
                Caption = 'Setup';

                action(Setup)
                {
                    Caption = 'Costing Setup';
                    ToolTip = 'Set up accounts, dimensions and background processing.';
                    RunObject = page "ZF Setup";
                }
                action(Rates)
                {
                    Caption = 'Cost Rates';
                    ToolTip = 'Maintain the cost per gram and per minute for each farm.';
                    RunObject = page "ZF Cost Rates";
                }
                action(Purposes)
                {
                    Caption = 'Print Purposes';
                    ToolTip = 'Set up the purposes and the account each one is posted to.';
                    RunObject = page "ZF Print Purposes";
                }
                action(Farms)
                {
                    Caption = 'Print Farms';
                    ToolTip = 'Set up the print farms.';
                    RunObject = page "ZF Farms";
                }
                action(JobQueue)
                {
                    Caption = 'Job Queue Entries';
                    ToolTip = 'View the background job that processes the events.';
                    RunObject = page "Job Queue Entries";
                }
            }
        }
    }
}
