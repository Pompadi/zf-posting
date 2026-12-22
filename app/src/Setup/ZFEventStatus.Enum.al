enum 50100 "ZF Event Status"
{
    Extensible = false;
    Caption = 'Event Status';

    value(0; New)
    {
        Caption = 'New';
    }
    value(1; Processed)
    {
        Caption = 'Processed';
    }
    value(2; Error)
    {
        Caption = 'Error';
    }
}
