pageextension 50351 "ZF RC Simulator" extends "ZF Pair Costing RC"
{
    layout
    {
        addafter(Activities)
        {
            part(ZFSimulator; "ZF Simulator Part")
            {
                ApplicationArea = All;
            }
        }
    }
}
