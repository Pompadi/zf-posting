pageextension 50351 "ZF RC Simulator" extends "ZF Pair Costing RC"
{
    layout
    {
        addfirst(RoleCenter)
        {
            part(ZFSimulator; "ZF Simulator Part")
            {
                ApplicationArea = All;
            }
        }
    }
}
