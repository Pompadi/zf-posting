/// <summary>
/// The job queue entry point, and the place that schedules it.
/// </summary>
codeunit 50105 "ZF Process Events Job"
{
    Access = Public;
    TableNo = "Job Queue Entry";

    trigger OnRun()
    var
        EventProcessor: Codeunit "ZF Event Processor";
    begin
        EventProcessor.ProcessPending();
    end;

    procedure IsScheduled(): Boolean
    var
        JobQueueEntry: Record "Job Queue Entry";
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", Codeunit::"ZF Process Events Job");
        exit(not JobQueueEntry.IsEmpty());
    end;

    /// <summary>
    /// Creates a job queue entry that runs every minute, unless one exists.
    /// </summary>
    procedure Schedule()
    var
        JobQueueEntry: Record "Job Queue Entry";
        BlankRecordId: RecordId;
    begin
        if IsScheduled() then
            exit;
        JobQueueEntry.ScheduleRecurrentJobQueueEntryWithFrequency(
            JobQueueEntry."Object Type to Run"::Codeunit, Codeunit::"ZF Process Events Job", BlankRecordId, 1);
    end;
}
