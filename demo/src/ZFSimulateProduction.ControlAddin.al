controladdin "ZF Simulate Production"
{
    Scripts = 'src/addin/simulate.js';
    StartupScript = 'src/addin/startup.js';
    StyleSheets = 'src/addin/simulate.css';
    // The width follows the column of the role center in both directions. A large
    // RequestedWidth without HorizontalShrink would make the control stick out over
    // the neighbouring parts when the column is narrower, for example at a higher zoom.
    RequestedHeight = 500;
    MinimumHeight = 500;
    MaximumHeight = 500;
    RequestedWidth = 300;
    MinimumWidth = 260;
    VerticalStretch = false;
    VerticalShrink = false;
    HorizontalStretch = true;
    HorizontalShrink = true;

    /// <summary>The control is loaded and can receive stats.</summary>
    event ControlReady();

    /// <summary>The user asked for Quantity pairs. Answer with BatchDone.</summary>
    event ProduceRequested(Quantity: Integer; DuplicatePercent: Integer; BadPercent: Integer);

    /// <summary>Start a background run now.</summary>
    event ProcessRequested();

    /// <summary>Switch the posting setting: "A" is per pair, "B" is summarized.</summary>
    event PresetRequested(Preset: Text);

    /// <summary>Create the example setup.</summary>
    event SetupRequested();

    /// <summary>Send fresh stats with UpdateStats.</summary>
    event StatsRequested();

    procedure BatchDone(Created: Integer);
    procedure UpdateStats(Stats: JsonObject);
}
