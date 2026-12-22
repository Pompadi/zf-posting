/// <summary>
/// For finance, and for the user the background job runs as: maintain rates, reprocess
/// events and run the processing. Posting itself also needs the standard permissions
/// for general ledger posting.
/// </summary>
permissionset 50102 "ZF Finance"
{
    Caption = 'Printed Pairs - Finance';
    Assignable = true;
    IncludedPermissionSets = "ZF View";
    Permissions =
        tabledata "ZF Cost Rate" = IMD,
        tabledata "ZF Print Event" = M,
        tabledata "ZF Pair Cost Entry" = I,
        tabledata "ZF Processing Run" = IM,
        codeunit "ZF Pair Costing" = X,
        codeunit "ZF Process Single Event" = X,
        codeunit "ZF Process Event Chunk" = X,
        codeunit "ZF Event Processor" = X,
        codeunit "ZF Process Events Job" = X;
}
