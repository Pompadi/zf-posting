codeunit 50300 "ZF Pair Costing Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "ZF Test Library";
        EventProcessor: Codeunit "ZF Event Processor";
        MessageMismatchLbl: Label 'Expected "%1" in the message "%2".', Locked = true;

    [Test]
    procedure SoldPairIsCostedAndPostedToCostOfGoodsSold()
    var
        PrintEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
    begin
        // [GIVEN] The sample event of the brief: HAM, Sold, 245.5 g, 118 minutes
        TestLibrary.Initialize();
        TestLibrary.ReceiveEvent(PrintEvent, 'HAM', 'Sold');

        // [WHEN] The background run processes it
        EventProcessor.ProcessPending();

        // [THEN] The pair costs 245.5 x 0.04 + 118 x 0.05 = 9.82 + 5.90 = 15.72
        PrintEvent.Get(PrintEvent."Entry No.");
        Assert.AreEqual(PrintEvent.Status::Processed, PrintEvent.Status, PrintEvent."Error Message");
        PairCostEntry.Get(PrintEvent."Cost Entry No.");
        Assert.AreEqual(9.82, PairCostEntry."Material Cost", 'Material cost');
        Assert.AreEqual(5.9, PairCostEntry."Machine Cost", 'Machine cost');
        Assert.AreEqual(15.72, PairCostEntry."Total Cost", 'Total cost');
        Assert.AreEqual(Today() - 1, PairCostEntry."Posting Date", 'Posting date');

        // [THEN] Cost of goods sold is debited, material and machine cost applied are credited
        Assert.AreEqual(PairCostEntry."Pair ID", PairCostEntry."G/L Document No.", 'The pair id is the document no.');
        Assert.AreEqual(15.72, TestLibrary.GLAmount(PairCostEntry."G/L Document No.", TestLibrary.SoldAccount()), 'Debit');
        Assert.AreEqual(-9.82, TestLibrary.GLAmount(PairCostEntry."G/L Document No.", TestLibrary.MaterialAccount()), 'Material credit');
        Assert.AreEqual(-5.9, TestLibrary.GLAmount(PairCostEntry."G/L Document No.", TestLibrary.MachineAccount()), 'Machine credit');
        Assert.AreEqual(4, TestLibrary.GLEntryCount(PairCostEntry."G/L Document No."), 'Number of G/L entries');

        // [THEN] The G/L entries carry the farm and the purpose as dimensions
        VerifyDimensions(PairCostEntry."G/L Document No.", 'HAM', 'SOLD');
    end;

    [Test]
    procedure MarketingAndResearchPairsArePostedToTheirOwnAccounts()
    var
        MarketingEvent: Record "ZF Print Event";
        ResearchEvent: Record "ZF Print Event";
        MarketingCost: Record "ZF Pair Cost Entry";
        ResearchCost: Record "ZF Pair Cost Entry";
    begin
        // [GIVEN] A marketing pair from Hamburg and an R&D pair from Austin
        TestLibrary.Initialize();
        TestLibrary.ReceiveEvent(MarketingEvent, 'HAM', 'Marketing');
        TestLibrary.ReceiveEvent(ResearchEvent, 'AUS', 'R&D');

        // [WHEN] The background run processes them
        EventProcessor.ProcessPending();

        // [THEN] Each one is debited to the account of its purpose, and to no other
        MarketingEvent.Get(MarketingEvent."Entry No.");
        MarketingCost.Get(MarketingEvent."Cost Entry No.");
        Assert.AreEqual(15.72, TestLibrary.GLAmount(MarketingCost."G/L Document No.", TestLibrary.MarketingAccount()), 'Marketing debit');
        Assert.AreEqual(0, TestLibrary.GLAmount(MarketingCost."G/L Document No.", TestLibrary.SoldAccount()), 'Marketing must not hit cost of goods sold');

        // [THEN] Austin uses its own rates: 245.5 x 0.05 + 118 x 0.06 = 12.28 + 7.08 = 19.36
        ResearchEvent.Get(ResearchEvent."Entry No.");
        ResearchCost.Get(ResearchEvent."Cost Entry No.");
        Assert.AreEqual(19.36, ResearchCost."Total Cost", 'Austin cost');
        Assert.AreEqual(19.36, TestLibrary.GLAmount(ResearchCost."G/L Document No.", TestLibrary.ResearchAccount()), 'R&D debit');
        VerifyDimensions(ResearchCost."G/L Document No.", 'AUS', 'R&D');
    end;

    [Test]
    procedure EventReceivedTwiceIsStoredAndPostedOnce()
    var
        FirstEvent: Record "ZF Print Event";
        SecondEvent: Record "ZF Print Event";
        ThirdEvent: Record "ZF Print Event";
        AllEvents: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        EventIntake: Codeunit "ZF Event Intake";
    begin
        // [GIVEN] An event
        TestLibrary.Initialize();
        Assert.IsTrue(TestLibrary.ReceiveEvent(FirstEvent, 'HAM', 'Sold'), 'The first receipt is new');

        // [WHEN] Core sends the same event again before it is processed
        SecondEvent := FirstEvent;
        SecondEvent."Entry No." := 0;
        Assert.IsFalse(EventIntake.Receive(SecondEvent), 'The second receipt is a duplicate');

        // [THEN] The existing event is returned and counted, and only one is stored
        Assert.AreEqual(FirstEvent."Entry No.", SecondEvent."Entry No.", 'The existing event is returned');
        Assert.AreEqual(1, SecondEvent."Duplicate Receipts", 'Duplicate counter');
        AllEvents.SetRange("Event ID", FirstEvent."Event ID");
        Assert.RecordCount(AllEvents, 1);

        // [WHEN] It is processed, and Core sends it a third time afterwards
        EventProcessor.ProcessPending();
        ThirdEvent := FirstEvent;
        ThirdEvent."Entry No." := 0;
        Assert.IsFalse(EventIntake.Receive(ThirdEvent), 'The third receipt is a duplicate');
        EventProcessor.ProcessPending();

        // [THEN] The pair is costed and posted exactly once
        Assert.AreEqual(ThirdEvent.Status::Processed, ThirdEvent.Status, 'The duplicate reports the status of the original');
        Assert.AreEqual(2, ThirdEvent."Duplicate Receipts", 'Duplicate counter');
        PairCostEntry.SetRange("Event ID", FirstEvent."Event ID");
        Assert.RecordCount(PairCostEntry, 1);
        PairCostEntry.FindFirst();
        Assert.AreEqual(15.72, TestLibrary.GLAmount(PairCostEntry."G/L Document No.", TestLibrary.SoldAccount()), 'Posted once');
    end;

    [Test]
    procedure EventWithoutEventIdIsRejectedAtIntake()
    var
        PrintEvent: Record "ZF Print Event";
        EventIntake: Codeunit "ZF Event Intake";
    begin
        // [GIVEN] An event without an event id
        TestLibrary.Initialize();
        PrintEvent."Pair ID" := 'P-NOEVENTID';

        // [WHEN] It is handed in  [THEN] It is refused, because a repeat could not be recognised
        asserterror EventIntake.Receive(PrintEvent);
        Assert.ExpectedError('eventId is required');
    end;

    [Test]
    procedure SecondEventForTheSamePairIsNotPosted()
    var
        FirstEvent: Record "ZF Print Event";
        SecondEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        PairId: Text;
    begin
        // [GIVEN] Two different events for the same pair
        TestLibrary.Initialize();
        PairId := TestLibrary.NewPairId();
        TestLibrary.ReceiveEvent(FirstEvent, PairId, 'HAM', 'Sold', 245.5, 118, CreateDateTime(Today() - 1, 120000T));
        TestLibrary.ReceiveEvent(SecondEvent, PairId, 'HAM', 'Marketing', 245.5, 118, CreateDateTime(Today() - 1, 120000T));

        // [WHEN] They are processed
        EventProcessor.ProcessPending();

        // [THEN] The first is posted, the second ends in Error and names the first
        FirstEvent.Get(FirstEvent."Entry No.");
        SecondEvent.Get(SecondEvent."Entry No.");
        Assert.AreEqual(FirstEvent.Status::Processed, FirstEvent.Status, FirstEvent."Error Message");
        Assert.AreEqual(SecondEvent.Status::Error, SecondEvent.Status, 'Status of the second event');
        VerifyMessageContains(SecondEvent."Error Message", 'already costed');
        PairCostEntry.SetRange("Pair ID", PairId);
        Assert.RecordCount(PairCostEntry, 1);
    end;

    [Test]
    procedure EventsWithWrongOrMissingDataEndInErrorAndAreNotPosted()
    var
        PrintEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        EntryNos: Dictionary of [Integer, Text];
        EntryNo: Integer;
        CostEntriesBefore: Integer;
        Yesterday: DateTime;
    begin
        // [GIVEN] One event for every kind of bad content
        TestLibrary.Initialize();
        Yesterday := CreateDateTime(Today() - 1, 120000T);
        CostEntriesBefore := PairCostEntry.Count();

        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'MUC', 'Sold', 245.5, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'not set up as a print farm');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), '', 'Sold', 245.5, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'farm is missing');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Giveaway', 245.5, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'not set up as a print purpose');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', '', 245.5, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'purpose is missing');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 0, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'materialGrams');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 245.5, -5, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'printMinutes');
        TestLibrary.ReceiveEvent(PrintEvent, '', 'HAM', 'Sold', 245.5, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'pairId is missing');
        TestLibrary.ReceiveEvent(PrintEvent, 'P-THIS-PAIR-ID-IS-FAR-TOO-LONG', 'HAM', 'Sold', 245.5, 118, Yesterday);
        EntryNos.Add(PrintEvent."Entry No.", 'longer than');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 245.5, 118, 0DT);
        EntryNos.Add(PrintEvent."Entry No.", 'producedAt is missing');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 245.5, 118, CreateDateTime(Today() + 2, 120000T));
        EntryNos.Add(PrintEvent."Entry No.", 'in the future');
        TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 245.5, 118, CreateDateTime(Today() - 800, 120000T));
        EntryNos.Add(PrintEvent."Entry No.", 'no cost rate');

        // [WHEN] The background run processes them
        EventProcessor.ProcessPending();

        // [THEN] Every one ends in Error with a message that names the problem
        foreach EntryNo in EntryNos.Keys() do begin
            PrintEvent.Get(EntryNo);
            Assert.AreEqual(PrintEvent.Status::Error, PrintEvent.Status, EntryNos.Get(EntryNo));
            VerifyMessageContains(PrintEvent."Error Message", EntryNos.Get(EntryNo));
            Assert.AreEqual(0, PrintEvent."Cost Entry No.", 'No cost entry');
        end;

        // [THEN] Nothing was costed
        Assert.AreEqual(CostEntriesBefore, PairCostEntry.Count(), 'No cost entries');
    end;

    [Test]
    procedure EventWithoutRateIsPostedAfterTheRateIsAddedAndItIsReprocessed()
    var
        PrintEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
    begin
        // [GIVEN] An event for a farm without a rate
        TestLibrary.Initialize();
        TestLibrary.DeleteRates();
        TestLibrary.ReceiveEvent(PrintEvent, 'HAM', 'Sold');
        EventProcessor.ProcessPending();
        PrintEvent.Get(PrintEvent."Entry No.");
        Assert.AreEqual(PrintEvent.Status::Error, PrintEvent.Status, 'Status without a rate');

        // [WHEN] Finance adds the rate and reprocesses the event
        TestLibrary.CreateRate('HAM', Today() - 30, 0.04, 0.05);
        PrintEvent.Reprocess();
        EventProcessor.ProcessPending();

        // [THEN] It is costed and posted
        PrintEvent.Get(PrintEvent."Entry No.");
        Assert.AreEqual(PrintEvent.Status::Processed, PrintEvent.Status, PrintEvent."Error Message");
        Assert.AreEqual('', PrintEvent."Error Message", 'The error message is cleared');
        PairCostEntry.Get(PrintEvent."Cost Entry No.");
        Assert.AreEqual(15.72, PairCostEntry."Total Cost", 'Total cost');
    end;

    [Test]
    procedure RateIsTheOneValidOnTheProductionDate()
    var
        OldEvent: Record "ZF Print Event";
        NewEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
    begin
        // [GIVEN] Hamburg raised its rates 10 days ago
        TestLibrary.Initialize();
        TestLibrary.CreateRate('HAM', Today() - 10, 0.05, 0.1);

        // [GIVEN] One pair produced before the change and one after
        TestLibrary.ReceiveEvent(OldEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 100, 100, CreateDateTime(Today() - 20, 120000T));
        TestLibrary.ReceiveEvent(NewEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 100, 100, CreateDateTime(Today() - 5, 120000T));

        // [WHEN] They are processed
        EventProcessor.ProcessPending();

        // [THEN] Each uses the rate of its production date
        OldEvent.Get(OldEvent."Entry No.");
        PairCostEntry.Get(OldEvent."Cost Entry No.");
        Assert.AreEqual(9, PairCostEntry."Total Cost", 'Old rate: 100 x 0.04 + 100 x 0.05');
        NewEvent.Get(NewEvent."Entry No.");
        PairCostEntry.Get(NewEvent."Cost Entry No.");
        Assert.AreEqual(15, PairCostEntry."Total Cost", 'New rate: 100 x 0.05 + 100 x 0.10');
    end;

    [Test]
    procedure SummarizedRunPostsOneDocumentPerDateFarmAndPurpose()
    var
        SoldEvent: array[3] of Record "ZF Print Event";
        MarketingEvent: Record "ZF Print Event";
        BadEvent: Record "ZF Print Event";
        SoldCost: Record "ZF Pair Cost Entry";
        MarketingCost: Record "ZF Pair Cost Entry";
        ProcessingRun: Record "ZF Processing Run";
        SoldDocumentNo: Code[20];
        RunNo: Integer;
        i: Integer;
    begin
        // [GIVEN] Summarized posting, three sold pairs, one marketing pair and one bad event
        TestLibrary.Initialize();
        TestLibrary.SetGranularity(Enum::"ZF G/L Granularity"::Summarized, 500);
        for i := 1 to 3 do
            TestLibrary.ReceiveEvent(SoldEvent[i], 'HAM', 'Sold');
        TestLibrary.ReceiveEvent(MarketingEvent, 'HAM', 'Marketing');
        TestLibrary.ReceiveEvent(BadEvent, 'MUC', 'Sold');

        // [WHEN] One run processes them
        RunNo := EventProcessor.ProcessPending();

        // [THEN] The three sold pairs share one G/L document with their summed cost
        for i := 1 to 3 do begin
            SoldEvent[i].Get(SoldEvent[i]."Entry No.");
            Assert.AreEqual(SoldEvent[i].Status::Processed, SoldEvent[i].Status, SoldEvent[i]."Error Message");
            SoldCost.Get(SoldEvent[i]."Cost Entry No.");
            Assert.AreEqual(15.72, SoldCost."Total Cost", 'Every pair keeps its own cost entry');
            if i = 1 then
                SoldDocumentNo := SoldCost."G/L Document No."
            else
                Assert.AreEqual(SoldDocumentNo, SoldCost."G/L Document No.", 'Same document');
        end;
        Assert.AreEqual(47.16, TestLibrary.GLAmount(SoldDocumentNo, TestLibrary.SoldAccount()), 'Summed debit: 3 x 15.72');
        Assert.AreEqual(-29.46, TestLibrary.GLAmount(SoldDocumentNo, TestLibrary.MaterialAccount()), 'Summed material: 3 x 9.82');
        Assert.AreEqual(-17.7, TestLibrary.GLAmount(SoldDocumentNo, TestLibrary.MachineAccount()), 'Summed machine: 3 x 5.90');
        Assert.AreEqual(4, TestLibrary.GLEntryCount(SoldDocumentNo), 'Four G/L entries for three pairs');
        VerifyDimensions(SoldDocumentNo, 'HAM', 'SOLD');

        // [THEN] The marketing pair has its own document
        MarketingEvent.Get(MarketingEvent."Entry No.");
        MarketingCost.Get(MarketingEvent."Cost Entry No.");
        Assert.AreNotEqual(SoldDocumentNo, MarketingCost."G/L Document No.", 'Another purpose is another document');
        Assert.AreEqual(15.72, TestLibrary.GLAmount(MarketingCost."G/L Document No.", TestLibrary.MarketingAccount()), 'Marketing debit');

        // [THEN] The bad event is in Error and did not stop the others
        BadEvent.Get(BadEvent."Entry No.");
        Assert.AreEqual(BadEvent.Status::Error, BadEvent.Status, 'Status of the bad event');

        // [THEN] The run reports what it did
        ProcessingRun.Get(RunNo);
        Assert.AreEqual(5, ProcessingRun.Events, 'Events');
        Assert.AreEqual(4, ProcessingRun.Processed, 'Processed');
        Assert.AreEqual(1, ProcessingRun.Errors, 'Errors');
        Assert.AreEqual(8, ProcessingRun."G/L Entries", 'G/L entries');
    end;

    [Test]
    procedure PostingErrorInSummarizedRunOnlyAffectsTheEventThatCausesIt()
    var
        SoldEvent: array[2] of Record "ZF Print Event";
        MarketingEvent: Record "ZF Print Event";
        PairCostEntry: Record "ZF Pair Cost Entry";
        i: Integer;
    begin
        // [GIVEN] Summarized posting and no retries
        TestLibrary.Initialize();
        TestLibrary.SetGranularity(Enum::"ZF G/L Granularity"::Summarized, 500);
        TestLibrary.SetMaxAttempts(1);

        // [GIVEN] Two sold pairs, and a marketing pair whose account is blocked,
        // which passes validation and fails when it is posted
        TestLibrary.ReceiveEvent(SoldEvent[1], 'HAM', 'Sold');
        TestLibrary.ReceiveEvent(MarketingEvent, 'HAM', 'Marketing');
        TestLibrary.ReceiveEvent(SoldEvent[2], 'HAM', 'Sold');
        TestLibrary.BlockGLAccount(TestLibrary.MarketingAccount());

        // [WHEN] The run processes them
        EventProcessor.ProcessPending();

        // [THEN] The sold pairs are posted
        for i := 1 to 2 do begin
            SoldEvent[i].Get(SoldEvent[i]."Entry No.");
            Assert.AreEqual(SoldEvent[i].Status::Processed, SoldEvent[i].Status, SoldEvent[i]."Error Message");
            PairCostEntry.Get(SoldEvent[i]."Cost Entry No.");
            Assert.AreEqual(15.72, TestLibrary.GLAmount(PairCostEntry."G/L Document No.", TestLibrary.SoldAccount()), 'Sold debit');
        end;

        // [THEN] The marketing pair is in Error with the posting error, and left nothing behind
        MarketingEvent.Get(MarketingEvent."Entry No.");
        Assert.AreEqual(MarketingEvent.Status::Error, MarketingEvent.Status, 'Status of the marketing event');
        Assert.AreNotEqual('', MarketingEvent."Error Message", 'The posting error is kept');
        Assert.AreEqual(1, MarketingEvent.Attempts, 'Attempts');
        PairCostEntry.SetRange("Event ID", MarketingEvent."Event ID");
        Assert.RecordIsEmpty(PairCostEntry);
    end;

    [Test]
    procedure TechnicalErrorIsRetriedUntilMaxAttempts()
    var
        PrintEvent: Record "ZF Print Event";
    begin
        // [GIVEN] Two attempts, and a pair whose account is blocked
        TestLibrary.Initialize();
        TestLibrary.SetMaxAttempts(2);
        TestLibrary.ReceiveEvent(PrintEvent, 'HAM', 'Sold');
        TestLibrary.BlockGLAccount(TestLibrary.SoldAccount());

        // [WHEN] The first run fails  [THEN] The event stays New for the next run
        EventProcessor.ProcessPending();
        PrintEvent.Get(PrintEvent."Entry No.");
        Assert.AreEqual(PrintEvent.Status::New, PrintEvent.Status, 'Status after the first attempt');
        Assert.AreEqual(1, PrintEvent.Attempts, 'Attempts after the first run');

        // [WHEN] The second run fails as well  [THEN] The event is set to Error
        EventProcessor.ProcessPending();
        PrintEvent.Get(PrintEvent."Entry No.");
        Assert.AreEqual(PrintEvent.Status::Error, PrintEvent.Status, 'Status after the last attempt');
        Assert.AreEqual(2, PrintEvent.Attempts, 'Attempts after the second run');
    end;

    [Test]
    procedure DetailedAndSummarizedPostingGiveTheSameTotals()
    var
        PrintEvent: Record "ZF Print Event";
        GLEntry: Record "G/L Entry";
        SoldBefore: Decimal;
        DetailedTotal: Decimal;
        SummarizedTotal: Decimal;
        i: Integer;
    begin
        // [GIVEN] Five pairs with different quantities, posted per pair
        TestLibrary.Initialize();
        GLEntry.SetRange("G/L Account No.", TestLibrary.SoldAccount());
        GLEntry.CalcSums(Amount);
        SoldBefore := GLEntry.Amount;
        for i := 1 to 5 do
            TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 200.3 + i * 7.7, 100 + i * 3, CreateDateTime(Today() - 1, 120000T));
        EventProcessor.ProcessPending();
        GLEntry.CalcSums(Amount);
        DetailedTotal := GLEntry.Amount - SoldBefore;

        // [WHEN] The same five pairs are posted summarized
        TestLibrary.SetGranularity(Enum::"ZF G/L Granularity"::Summarized, 2);
        for i := 1 to 5 do
            TestLibrary.ReceiveEvent(PrintEvent, TestLibrary.NewPairId(), 'HAM', 'Sold', 200.3 + i * 7.7, 100 + i * 3, CreateDateTime(Today() - 1, 120000T));
        EventProcessor.ProcessPending();
        GLEntry.CalcSums(Amount);
        SummarizedTotal := GLEntry.Amount - SoldBefore - DetailedTotal;

        // [THEN] The general ledger shows the same amount: rounding happens per pair in both cases
        Assert.AreNotEqual(0, DetailedTotal, 'Something was posted');
        Assert.AreEqual(DetailedTotal, SummarizedTotal, 'Same total in both modes');
    end;

    local procedure VerifyMessageContains(Message: Text; Expected: Text)
    begin
        Assert.IsTrue(Message.Contains(Expected), StrSubstNo(MessageMismatchLbl, Expected, Message));
    end;

    local procedure VerifyDimensions(DocumentNo: Code[20]; FarmValue: Code[20]; PurposeValue: Code[20])
    var
        GLEntry: Record "G/L Entry";
        DimensionSetEntry: Record "Dimension Set Entry";
    begin
        GLEntry.SetRange("Document No.", DocumentNo);
        GLEntry.FindSet();
        repeat
            DimensionSetEntry.Get(GLEntry."Dimension Set ID", TestLibrary.FarmDimension());
            Assert.AreEqual(FarmValue, DimensionSetEntry."Dimension Value Code", 'Farm dimension');
            DimensionSetEntry.Get(GLEntry."Dimension Set ID", TestLibrary.PurposeDimension());
            Assert.AreEqual(PurposeValue, DimensionSetEntry."Dimension Value Code", 'Purpose dimension');
        until GLEntry.Next() = 0;
    end;
}
