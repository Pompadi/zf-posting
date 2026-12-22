/// <summary>
/// The one way an event enters Business Central. The API page calls it, and so does
/// anything else that creates events, so the duplicate rule exists in one place.
/// </summary>
codeunit 50100 "ZF Event Intake"
{
    Access = Public;
    Permissions = tabledata "ZF Print Event" = rim;

    var
        EventIdMissingErr: Label 'eventId is required. Without it a repeated event cannot be recognised.';

    /// <summary>
    /// Stores the event. If an event with the same Event ID exists, nothing is stored;
    /// the existing event is returned in PrintEvent and its duplicate counter goes up.
    /// </summary>
    /// <returns>True if the event is new.</returns>
    procedure Receive(var PrintEvent: Record "ZF Print Event"): Boolean
    var
        ExistingEvent: Record "ZF Print Event";
    begin
        if PrintEvent."Event ID" = '' then
            Error(EventIdMissingErr);

        ExistingEvent.SetCurrentKey("Event ID");
        ExistingEvent.SetRange("Event ID", PrintEvent."Event ID");
        if not ExistingEvent.IsEmpty() then begin
            ExistingEvent.ReadIsolation := IsolationLevel::UpdLock;
            ExistingEvent.FindFirst();
            ExistingEvent."Duplicate Receipts" += 1;
            ExistingEvent.Modify();
            PrintEvent := ExistingEvent;
            exit(false);
        end;

        PrintEvent."Entry No." := 0;
        PrintEvent.Status := PrintEvent.Status::New;
        PrintEvent."Error Message" := '';
        PrintEvent.Attempts := 0;
        PrintEvent."Duplicate Receipts" := 0;
        PrintEvent."Received At" := CurrentDateTime();
        PrintEvent."Processed At" := 0DT;
        PrintEvent."Cost Entry No." := 0;
        PrintEvent.Insert(true);
        exit(true);
    end;
}
