/* Production simulator for the Printed Pair Costing demo.
   Click the button for one pair. Hold it and the batch size ramps up.
   The next batch is only sent after Business Central confirmed the previous one. */
var ZFSimulator = (function () {
    'use strict';

    var RAMP = [1, 1, 1, 5, 5, 5, 25, 25, 25, 100, 100, 100, 500];
    var TICK_MS = 250;
    var POLL_MS = 2000;
    var MAX_PER_CALL = 1000;

    var el = {};
    var state = {
        pending: 0,       // pairs requested but not yet sent
        busy: false,      // a batch is on its way to Business Central
        sent: 0,          // pairs created in this session
        tick: 0,
        holdTimer: null,
        preset: 'A',
        running: false,
        setupComplete: true
    };

    function invoke(name, args) {
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod(name, args || []);
    }

    function h(tag, className, text) {
        var node = document.createElement(tag);
        if (className) { node.className = className; }
        if (text !== undefined) { node.textContent = text; }
        return node;
    }

    function fmt(value, digits) {
        return Number(value || 0).toLocaleString('en-US', {
            minimumFractionDigits: digits || 0,
            maximumFractionDigits: digits || 0
        });
    }

    function tile(label, key, modifier) {
        var box = h('div', 'zf-tile' + (modifier ? ' zf-tile--' + modifier : ''));
        el[key] = h('div', 'zf-tile__value', '0');
        box.appendChild(el[key]);
        box.appendChild(h('div', 'zf-tile__label', label));
        return box;
    }

    function slider(label, key, initial) {
        var row = h('label', 'zf-slider');
        var caption = h('span', 'zf-slider__label', label);
        var value = h('span', 'zf-slider__value', initial + ' %');
        var input = h('input');
        input.type = 'range';
        input.min = '0';
        input.max = '30';
        input.value = String(initial);
        input.addEventListener('input', function () { value.textContent = input.value + ' %'; });
        el[key] = input;
        row.appendChild(caption);
        row.appendChild(input);
        row.appendChild(value);
        return row;
    }

    function build(root) {
        root.innerHTML = '';
        var panel = h('div', 'zf');

        // left: the button
        var left = h('div', 'zf-col zf-col--produce');
        el.stage = h('div', 'zf-stage');
        el.button = h('button', 'zf-button');
        el.button.type = 'button';
        el.button.appendChild(h('span', 'zf-button__icon', '\uD83D\uDC5F'));
        el.button.appendChild(h('span', 'zf-button__title', 'Simulate Production'));
        el.button.appendChild(h('span', 'zf-button__hint', 'click: 1 pair \u00B7 hold: many'));
        el.stage.appendChild(el.button);
        left.appendChild(el.stage);

        el.rate = h('div', 'zf-rate', 'ready');
        left.appendChild(el.rate);
        el.sent = h('div', 'zf-sent', '0 pairs sent');
        left.appendChild(el.sent);
        left.appendChild(slider('Repeated events', 'duplicates', 5));
        left.appendChild(slider('Bad events', 'bad', 3));

        // right: state and performance
        var right = h('div', 'zf-col zf-col--state');
        var tiles = h('div', 'zf-tiles');
        tiles.appendChild(tile('Waiting', 'waiting'));
        tiles.appendChild(tile('Processed', 'processed', 'good'));
        tiles.appendChild(tile('Errors', 'errors', 'bad'));
        tiles.appendChild(tile('Repeats ignored', 'duplicatesIgnored'));
        right.appendChild(tiles);

        var controls = h('div', 'zf-controls');
        var presets = h('div', 'zf-presets');
        el.presetA = h('button', 'zf-preset zf-preset--a', 'A \u00B7 Detailed');
        el.presetA.type = 'button';
        el.presetA.title = 'One G/L document per pair, one transaction per pair';
        el.presetB = h('button', 'zf-preset zf-preset--b', 'B \u00B7 Summarized');
        el.presetB.type = 'button';
        el.presetB.title = 'One G/L document per run, date, farm and purpose; many pairs per transaction';
        presets.appendChild(el.presetA);
        presets.appendChild(el.presetB);
        controls.appendChild(presets);
        el.process = h('button', 'zf-process', 'Process now');
        el.process.type = 'button';
        controls.appendChild(el.process);
        right.appendChild(controls);

        el.presetNote = h('div', 'zf-note', '');
        right.appendChild(el.presetNote);

        right.appendChild(h('div', 'zf-heading', 'Last runs \u00B7 pairs per second'));
        el.runs = h('div', 'zf-runs');
        right.appendChild(el.runs);

        el.setup = h('div', 'zf-setup');
        el.setup.appendChild(h('span', '', 'Farms, purposes, rates or accounts are missing.'));
        el.setupButton = h('button', 'zf-process', 'Create demo setup');
        el.setupButton.type = 'button';
        el.setup.appendChild(el.setupButton);

        panel.appendChild(left);
        panel.appendChild(right);
        root.appendChild(el.setup);
        root.appendChild(panel);
    }

    // ---- producing -------------------------------------------------------

    function flush() {
        if (state.busy || state.pending === 0) { return; }
        var quantity = Math.min(state.pending, MAX_PER_CALL);
        state.pending -= quantity;
        state.busy = true;
        invoke('ProduceRequested', [quantity, Number(el.duplicates.value), Number(el.bad.value)]);
        renderRate();
    }

    function request(quantity) {
        state.pending += quantity;
        launchShoes(quantity);
        flush();
        renderRate();
    }

    function startHold(event) {
        if (!state.setupComplete || state.holdTimer) { return; }
        event.preventDefault();
        el.button.classList.add('zf-button--down');
        state.tick = 0;
        request(1);
        state.holdTimer = window.setInterval(function () {
            state.tick += 1;
            request(RAMP[Math.min(state.tick, RAMP.length - 1)]);
        }, TICK_MS);
    }

    function stopHold() {
        if (!state.holdTimer) { return; }
        window.clearInterval(state.holdTimer);
        state.holdTimer = null;
        state.tick = 0;
        el.button.classList.remove('zf-button--down');
        renderRate();
    }

    function launchShoes(quantity) {
        var count = Math.min(10, Math.max(1, Math.round(Math.log(quantity + 1) * 1.6)));
        for (var i = 0; i < count; i++) {
            var shoe = h('span', 'zf-shoe', '\uD83D\uDC5F');
            shoe.style.setProperty('--dx', Math.round((Math.random() - 0.5) * 260) + 'px');
            shoe.style.setProperty('--rot', Math.round((Math.random() - 0.5) * 120) + 'deg');
            shoe.style.animationDelay = Math.round(Math.random() * 120) + 'ms';
            shoe.addEventListener('animationend', function (e) { e.target.remove(); });
            el.stage.appendChild(shoe);
        }
    }

    function renderRate() {
        if (state.holdTimer) {
            el.rate.textContent = '\u00D7 ' + fmt(RAMP[Math.min(state.tick, RAMP.length - 1)]) + ' per tick';
        } else if (state.busy || state.pending > 0) {
            el.rate.textContent = 'sending ' + fmt(state.pending) + ' more\u2026';
        } else {
            el.rate.textContent = 'ready';
        }
        el.rate.classList.toggle('zf-rate--hot', Boolean(state.holdTimer) && state.tick >= 6);
        el.sent.textContent = fmt(state.sent) + ' pairs sent';
    }

    // ---- stats -----------------------------------------------------------

    function renderRuns(runs) {
        el.runs.innerHTML = '';
        if (!runs || runs.length === 0) {
            el.runs.appendChild(h('div', 'zf-empty', 'No runs yet. Produce some pairs, then choose Process now.'));
            return;
        }
        var max = 1;
        runs.forEach(function (run) { max = Math.max(max, run.pairsPerSecond || 0); });
        runs.forEach(function (run) {
            var row = h('div', 'zf-run');
            row.appendChild(h('div', 'zf-run__badge zf-run__badge--' + run.preset.toLowerCase(), run.preset));
            var body = h('div', 'zf-run__body');
            var bar = h('div', 'zf-run__bar zf-run__bar--' + run.preset.toLowerCase());
            bar.style.width = (run.finished ? Math.max(2, Math.round((run.pairsPerSecond || 0) / max * 100)) : 2) + '%';
            body.appendChild(bar);
            var detail = run.finished
                ? fmt(run.events) + ' pairs \u00B7 ' + fmt(run.durationMs / 1000, 1) + ' s \u00B7 ' +
                  fmt(run.events ? run.sqlStatements / run.events : 0, 1) + ' SQL/pair \u00B7 ' + fmt(run.glEntries) + ' G/L entries'
                : fmt(run.events) + ' pairs \u00B7 running\u2026';
            body.appendChild(h('div', 'zf-run__detail', '#' + run.no + ' \u00B7 ' + detail));
            row.appendChild(body);
            row.appendChild(h('div', 'zf-run__value', run.finished ? fmt(run.pairsPerSecond, 1) + '/s' : '\u2026'));
            el.runs.appendChild(row);
        });
    }

    function updateStats(stats) {
        state.preset = stats.preset;
        state.running = stats.running;
        state.setupComplete = stats.setupComplete;

        el.waiting.textContent = fmt(stats.waiting);
        el.processed.textContent = fmt(stats.processed);
        el.errors.textContent = fmt(stats.errors);
        el.duplicatesIgnored.textContent = fmt(stats.duplicates);

        el.presetA.classList.toggle('zf-preset--active', stats.preset === 'A');
        el.presetB.classList.toggle('zf-preset--active', stats.preset === 'B');
        el.presetNote.textContent = stats.preset === 'A'
            ? 'A: every pair is its own transaction and its own G/L document.'
            : 'B: ' + fmt(stats.eventsPerTransaction) + ' pairs per transaction, one G/L document per date, farm and purpose.';

        el.process.disabled = stats.running || !stats.setupComplete;
        el.process.textContent = stats.running ? 'Processing\u2026' : 'Process now';
        el.setup.style.display = stats.setupComplete ? 'none' : 'flex';
        el.button.disabled = !stats.setupComplete;

        renderRuns(stats.runs);
    }

    function batchDone(created) {
        state.busy = false;
        state.sent += created;
        renderRate();
        flush();
    }

    function init(root) {
        build(root);

        el.button.addEventListener('pointerdown', startHold);
        ['pointerup', 'pointerleave', 'pointercancel', 'blur'].forEach(function (name) {
            el.button.addEventListener(name, stopHold);
        });
        el.button.addEventListener('keydown', function (e) {
            if ((e.key === ' ' || e.key === 'Enter') && !e.repeat) { startHold(e); }
        });
        el.button.addEventListener('keyup', stopHold);
        window.addEventListener('blur', stopHold);

        el.presetA.addEventListener('click', function () { invoke('PresetRequested', ['A']); });
        el.presetB.addEventListener('click', function () { invoke('PresetRequested', ['B']); });
        el.process.addEventListener('click', function () {
            el.process.disabled = true;
            invoke('ProcessRequested');
        });
        el.setupButton.addEventListener('click', function () { invoke('SetupRequested'); });

        // While a batch is being sent, its answer already carries fresh stats.
        window.setInterval(function () {
            if (!state.busy) { invoke('StatsRequested'); }
        }, POLL_MS);

        renderRate();
        renderRuns([]);
    }

    return { init: init, batchDone: batchDone, updateStats: updateStats };
})();

// Called from AL.
function BatchDone(created) { ZFSimulator.batchDone(created); }
function UpdateStats(stats) { ZFSimulator.updateStats(stats); }
