controladdin "ZF Simulate Production"
{
    Scripts = 'src/addin/simulate.js';
    StartupScript = 'src/addin/startup.js';
    StyleSheets = 'src/addin/simulate.css';
    RequestedHeight = 500;
    MinimumHeight = 500;
    RequestedWidth = 900;
    MinimumWidth = 320;
    VerticalStretch = false;
    HorizontalStretch = true;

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
