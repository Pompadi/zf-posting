permissionset 50350 "ZF Demo"
{
    Caption = 'Printed Pairs - Demo';
    Assignable = true;
    IncludedPermissionSets = "ZF Admin";
    Permissions =
        page "ZF Simulator Part" = X,
        codeunit "ZF Production Simulator" = X,
        codeunit "ZF Demo Setup" = X;
}
