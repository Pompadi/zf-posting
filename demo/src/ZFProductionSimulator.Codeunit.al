/// <summary>
/// Plays the role of Core: creates plausible events and hands them to the same intake
/// the API page uses. A share of them can be repeats or have bad content.
/// </summary>
codeunit 50350 "ZF Production Simulator"
{
    var
        LastEvent: Record "ZF Print Event";
        HasLastEvent: Boolean;

    /// <returns>The number of events that were new, so without the repeats.</returns>
    procedure Produce(Quantity: Integer; DuplicatePercent: Integer; BadPercent: Integer) Created: Integer
    var
        PrintEvent: Record "ZF Print Event";
        EventIntake: Codeunit "ZF Event Intake";
        i: Integer;
    begin
        if Quantity > MaxQuantityPerCall() then
            Quantity := MaxQuantityPerCall();

        for i := 1 to Quantity do begin
            if HasLastEvent and (Random(100) <= DuplicatePercent) then begin
                // Core sends an event again.
                PrintEvent := LastEvent;
                PrintEvent."Entry No." := 0;
            end else begin
                BuildEvent(PrintEvent);
                if Random(100) <= BadPercent then
                    BreakEvent(PrintEvent);
            end;

            if EventIntake.Receive(PrintEvent) then begin
                Created += 1;
                LastEvent := PrintEvent;
                HasLastEvent := true;
            end;
        end;
    end;

    procedure MaxQuantityPerCall(): Integer
    begin
        exit(1000);
    end;

    local procedure BuildEvent(var PrintEvent: Record "ZF Print Event")
    var
        Roll: Integer;
    begin
        Clear(PrintEvent);
        PrintEvent."Event ID" := 'evt-' + CopyStr(NewToken(), 1, 16);
        PrintEvent."Pair ID" := 'P-' + CopyStr(NewToken(), 1, 12);
        PrintEvent."Design ID" := 'D-' + Format(7700 + Random(120), 0, 9);
        PrintEvent.Size := Format(35 + Random(13), 0, 9);

        if Random(100) <= 60 then
            PrintEvent.Farm := 'HAM'
        else
            PrintEvent.Farm := 'AUS';

        Roll := Random(100);
        case true of
            Roll <= 85:
                PrintEvent.Purpose := 'Sold';
            Roll <= 95:
                PrintEvent.Purpose := 'Marketing';
            else
                PrintEvent.Purpose := 'R&D';
        end;

        PrintEvent."Material Grams" := 180 + Random(1400) / 10;
        PrintEvent."Print Minutes" := 90 + Random(60);
        // Finished within the last minute, so the UTC date is today.
        PrintEvent."Produced At" := CurrentDateTime() - Random(60) * 1000;
    end;

    local procedure BreakEvent(var PrintEvent: Record "ZF Print Event")
    begin
        case Random(5) of
            1:
                PrintEvent.Farm := 'MUC';
            2:
                PrintEvent.Purpose := 'Giveaway';
            3:
                PrintEvent."Material Grams" := -PrintEvent."Material Grams";
            4:
                PrintEvent."Print Minutes" := 0;
            5:
                PrintEvent."Pair ID" := '';
        end;
    end;

    local procedure NewToken(): Text
    begin
        exit(DelChr(Format(CreateGuid()), '=', '{}-'));
    end;
}
