/// <summary>
/// POST .../api/zellerfeld/production/v1.0/companies({id})/printedPairEvents
/// The property names are the ones Core already sends. The call only stores the event;
/// costing and posting happen in the background.
/// </summary>
page 50100 "ZF Print Event API"
{
    PageType = API;
    APIPublisher = 'zellerfeld';
    APIGroup = 'production';
    APIVersion = 'v1.0';
    EntityName = 'printedPairEvent';
    EntitySetName = 'printedPairEvents';
    EntityCaption = 'Printed Pair Event';
    EntitySetCaption = 'Printed Pair Events';
    SourceTable = "ZF Print Event";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Events)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(eventId; Rec."Event ID")
                {
                    Caption = 'Event Id';
                }
                field(pairId; Rec."Pair ID")
                {
                    Caption = 'Pair Id';
                }
                field(designId; Rec."Design ID")
                {
                    Caption = 'Design Id';
                }
                field(size; Rec.Size)
                {
                    Caption = 'Size';
                }
                field(farm; Rec.Farm)
                {
                    Caption = 'Farm';
                }
                field(purpose; Rec.Purpose)
                {
                    Caption = 'Purpose';
                }
                field(materialGrams; Rec."Material Grams")
                {
                    Caption = 'Material Grams';
                }
                field(printMinutes; Rec."Print Minutes")
                {
                    Caption = 'Print Minutes';
                }
                field(producedAt; Rec."Produced At")
                {
                    Caption = 'Produced At';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                    Editable = false;
                }
                field(errorMessage; Rec."Error Message")
                {
                    Caption = 'Error Message';
                    Editable = false;
                }
                field(duplicateReceipts; Rec."Duplicate Receipts")
                {
                    Caption = 'Duplicate Receipts';
                    Editable = false;
                }
                field(receivedAt; Rec."Received At")
                {
                    Caption = 'Received At';
                    Editable = false;
                }
                field(processedAt; Rec."Processed At")
                {
                    Caption = 'Processed At';
                    Editable = false;
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        EventIntake: Codeunit "ZF Event Intake";
    begin
        // The intake inserts the record itself, or returns the event that already exists.
        // Returning false stops the platform from inserting again; Rec is the response.
        EventIntake.Receive(Rec);
        exit(false);
    end;
}
