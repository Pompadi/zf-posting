/// <summary>
/// For the application user Core signs in with. It can hand in events and read their
/// status, and nothing else: it cannot read rates or cost, and it cannot post.
/// </summary>
permissionset 50100 "ZF Core API"
{
    Caption = 'Printed Pairs - Core API';
    Assignable = true;
    Permissions =
        tabledata "ZF Print Event" = RIM,
        table "ZF Print Event" = X,
        page "ZF Print Event API" = X,
        codeunit "ZF Event Intake" = X;
}
