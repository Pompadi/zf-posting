table 50106 "ZF Processing Run"
{
    Caption = 'Pair Processing Run';
    DataClassification = SystemMetadata;
    DrillDownPageId = "ZF Processing Runs";
    LookupPageId = "ZF Processing Runs";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the number of the run.';
            AutoIncrement = true;
        }
        field(2; "Started At"; DateTime)
        {
            Caption = 'Started At';
            ToolTip = 'Specifies when the run started.';
        }
        field(3; "Finished At"; DateTime)
        {
            Caption = 'Finished At';
            ToolTip = 'Specifies when the run finished.';
        }
        field(4; "G/L Granularity"; Enum "ZF G/L Granularity")
        {
            Caption = 'G/L Granularity';
            ToolTip = 'Specifies the G/L granularity the run used.';
        }
        field(5; "Events per Transaction"; Integer)
        {
            Caption = 'Events per Transaction';
            ToolTip = 'Specifies how many events the run processed in one transaction.';
        }
        field(10; Events; Integer)
        {
            Caption = 'Events';
            ToolTip = 'Specifies how many events the run picked up.';
        }
        field(11; Processed; Integer)
        {
            Caption = 'Processed';
            ToolTip = 'Specifies how many events were costed and posted.';
        }
        field(12; Errors; Integer)
        {
            Caption = 'Errors';
            ToolTip = 'Specifies how many events ended with an error.';
        }
        field(13; "Retries Pending"; Integer)
        {
            Caption = 'Retries Pending';
            ToolTip = 'Specifies how many events failed with a technical error and will be tried again.';
        }
        field(20; "Duration (ms)"; Integer)
        {
            Caption = 'Duration (ms)';
            ToolTip = 'Specifies how long the run took, in milliseconds.';
        }
        field(21; "Pairs per Second"; Decimal)
        {
            Caption = 'Pairs per Second';
            ToolTip = 'Specifies the throughput of the run.';
            DecimalPlaces = 0 : 1;
        }
        field(22; "SQL Statements"; BigInteger)
        {
            Caption = 'SQL Statements';
            ToolTip = 'Specifies how many SQL statements the run executed.';
        }
        field(23; "SQL Rows Read"; BigInteger)
        {
            Caption = 'SQL Rows Read';
            ToolTip = 'Specifies how many rows the run read from the database.';
        }
        field(24; "G/L Entries"; Integer)
        {
            Caption = 'G/L Entries';
            ToolTip = 'Specifies how many G/L entries the run created.';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
