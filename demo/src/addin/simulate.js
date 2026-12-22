/* "Simulate Production" button for the Printed Pair Costing demo.
   Click for one pair. Hold and the batch size ramps up.
   The next batch is only sent after Business Central confirmed the previous one. */
var ZFSimulator = (function () {
    'use strict';

    var RAMP = [1, 1, 1, 5, 5, 5, 25, 25, 25, 100, 100, 100, 500];
    var TICK_MS = 250;
    var MAX_PER_CALL = 1000;
    var HINT = 'click: 1 pair \u00B7 hold: many';

    var el = {};
    var state = {
        pending: 0,     // pairs requested but not yet sent
        busy: false,    // a batch is on its way to Business Central
        sent: 0,        // pairs created in this session
        tick: 0,
        holdTimer: null
    };

    function h(tag, className, text) {
        var node = document.createElement(tag);
        if (className) { node.className = className; }
        if (text !== undefined) { node.textContent = text; }
        return node;
    }

    function fmt(value) {
        return Number(value || 0).toLocaleString('en-US');
    }

    function render() {
        var text;
        if (state.holdTimer) {
            text = '\u00D7 ' + fmt(RAMP[Math.min(state.tick, RAMP.length - 1)]) + ' per tick';
        } else if (state.busy || state.pending > 0) {
            text = 'sending ' + fmt(state.pending) + ' more\u2026';
        } else if (state.sent > 0) {
            text = fmt(state.sent) + ' pairs sent';
        } else {
            text = HINT;
        }
        el.hint.textContent = text;
    }

    function flush() {
        if (state.busy || state.pending === 0) { return; }
        var quantity = Math.min(state.pending, MAX_PER_CALL);
        state.pending -= quantity;
        state.busy = true;
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod('ProduceRequested', [quantity]);
    }

    function request(quantity) {
        state.pending += quantity;
        launchShoes(quantity);
        flush();
        render();
    }

    function startHold(event) {
        if (state.holdTimer) { return; }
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
        render();
    }

    function launchShoes(quantity) {
        var count = Math.min(8, Math.max(1, Math.round(Math.log(quantity + 1) * 1.4)));
        for (var i = 0; i < count; i++) {
            var shoe = h('span', 'zf-shoe', '\uD83D\uDC5F');
            shoe.style.setProperty('--dx', Math.round((Math.random() - 0.5) * 180) + 'px');
            shoe.style.setProperty('--rot', Math.round((Math.random() - 0.5) * 120) + 'deg');
            shoe.style.animationDelay = Math.round(Math.random() * 120) + 'ms';
            shoe.addEventListener('animationend', function (e) { e.target.remove(); });
            el.stage.appendChild(shoe);
        }
    }

    function batchDone(created) {
        state.busy = false;
        state.sent += created;
        flush();
        render();
    }

    function init(root) {
        root.innerHTML = '';
        el.stage = h('div', 'zf-stage');
        el.button = h('button', 'zf-button');
        el.button.type = 'button';
        el.button.appendChild(h('span', 'zf-button__icon', '\uD83D\uDC5F'));
        el.button.appendChild(h('span', 'zf-button__title', 'Simulate Production'));
        el.hint = h('span', 'zf-button__hint', HINT);
        el.button.appendChild(el.hint);
        el.stage.appendChild(el.button);
        root.appendChild(el.stage);

        el.button.addEventListener('pointerdown', startHold);
        ['pointerup', 'pointerleave', 'pointercancel', 'blur'].forEach(function (name) {
            el.button.addEventListener(name, stopHold);
        });
        el.button.addEventListener('keydown', function (e) {
            if ((e.key === ' ' || e.key === 'Enter') && !e.repeat) { startHold(e); }
        });
        el.button.addEventListener('keyup', stopHold);
        window.addEventListener('blur', stopHold);
        render();
    }

    return { init: init, batchDone: batchDone };
})();

// Called from AL.
function BatchDone(created) { ZFSimulator.batchDone(created); }
