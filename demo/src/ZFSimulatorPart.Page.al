page 50350 "ZF Simulator Part"
{
    Caption = 'Production Simulator';
    PageType = CardPart;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            usercontrol(Simulator; "ZF Simulate Production")
            {
                trigger ProduceRequested(Quantity: Integer)
                var
                    DemoSetup: Codeunit "ZF Demo Setup";
                    Created: Integer;
                begin
                    // The first press also creates the example setup, so the demo needs no preparation.
                    if not DemoSetup.IsSetupComplete() then
                        DemoSetup.CreateSetup();
                    if Quantity > 0 then
                        Created := ProductionSimulator.Produce(Quantity, DuplicatePercent(), BadPercent());
                    CurrPage.Simulator.BatchDone(Created);
                end;
            }
        }
    }

    var
        ProductionSimulator: Codeunit "ZF Production Simulator";

    local procedure DuplicatePercent(): Integer
    begin
        exit(5);
    end;

    local procedure BadPercent(): Integer
    begin
        exit(3);
    end;
}
