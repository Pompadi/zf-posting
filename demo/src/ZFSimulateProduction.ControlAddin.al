controladdin "ZF Simulate Production"
{
    Scripts = 'src/addin/simulate.js';
    StartupScript = 'src/addin/startup.js';
    StyleSheets = 'src/addin/simulate.css';
    // Sized like any other role center part: the width follows the column, in both
    // directions, so three parts fit in a row and nothing sticks out at a higher zoom.
    RequestedHeight = 250;
    MinimumHeight = 250;
    MaximumHeight = 250;
    RequestedWidth = 250;
    MinimumWidth = 200;
    VerticalStretch = false;
    VerticalShrink = false;
    HorizontalStretch = true;
    HorizontalShrink = true;

    /// <summary>The control is loaded.</summary>
    event ControlReady();

    /// <summary>The user asked for Quantity pairs. Answer with BatchDone.</summary>
    event ProduceRequested(Quantity: Integer);

    procedure BatchDone(Created: Integer);
}
