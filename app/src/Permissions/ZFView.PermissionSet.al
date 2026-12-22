permissionset 50101 "ZF View"
{
    Caption = 'Printed Pairs - View';
    Assignable = true;
    Permissions =
        tabledata "ZF Setup" = R,
        tabledata "ZF Farm" = R,
        tabledata "ZF Print Purpose" = R,
        tabledata "ZF Cost Rate" = R,
        tabledata "ZF Print Event" = R,
        tabledata "ZF Pair Cost Entry" = R,
        tabledata "ZF Processing Run" = R,
        tabledata "ZF Cue" = RIM,
        table "ZF Setup" = X,
        table "ZF Farm" = X,
        table "ZF Print Purpose" = X,
        table "ZF Cost Rate" = X,
        table "ZF Print Event" = X,
        table "ZF Pair Cost Entry" = X,
        table "ZF Processing Run" = X,
        table "ZF Cue" = X,
        page "ZF Setup" = X,
        page "ZF Farms" = X,
        page "ZF Print Purposes" = X,
        page "ZF Cost Rates" = X,
        page "ZF Print Events" = X,
        page "ZF Pair Cost Entries" = X,
        page "ZF Processing Runs" = X,
        page "ZF Processing Runs Part" = X,
        page "ZF Pair Costing RC" = X,
        page "ZF Activities" = X,
        page "ZF Purpose Cost Part" = X;
}
