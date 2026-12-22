permissionset 50103 "ZF Admin"
{
    Caption = 'Printed Pairs - Admin';
    Assignable = true;
    IncludedPermissionSets = "ZF Finance";
    Permissions =
        tabledata "ZF Setup" = IMD,
        tabledata "ZF Farm" = IMD,
        tabledata "ZF Print Purpose" = IMD,
        tabledata "ZF Print Event" = ID,
        tabledata "ZF Processing Run" = D,
        codeunit "ZF Event Intake" = X;
}
