import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Minimal: just the time, inspired by the watch face of the Fenix 8's Sleep
// focus mode (Focus Modes > Sleep), with filled digits instead of outlines.
// White on black, redrawn once per minute, no timers, no animation, no
// sensors, no network.
//
// Two build variants, selected by the USE_SMALL constant below:
//   false (default): Bionic Bold, matching the Sleep focus mode face.
//   true:            Bionic Medium, matching Garmin's default watch face in
//                    energy saving mode.
//
// Font, size and position match the respective face pixel for pixel on the
// device: positioned by baseline and centered as one string with the font's
// own tabular spacing. No built-in font preset has these sizes, hence the
// vector fonts. The constants below were measured on the watch itself; the
// simulator renders ~1 px differently.
class MinimalView extends WatchUi.WatchFace {

    // Set to true for the Small (Bionic Medium, energy saving) build.
    private const USE_SMALL = false;

    // --- Large: Bionic Bold, Sleep focus mode face ---
    // getVectorFont :size (ascent + descent); gives 103 px tall digits.
    private const LARGE_SIZE = 204;
    // Digits span rows LARGE_TOP..LARGE_BASELINE - 1.
    private const LARGE_TOP = 171;
    private const LARGE_BASELINE = 274;
    private const LARGE_CENTER_X = 226;

    // --- Small: Bionic Medium, energy saving mode face ---
    // Gives 77 px tall digits (measured on device 2026-12-31).
    private const SMALL_SIZE = 153;
    // Digits span rows SMALL_TOP..SMALL_BASELINE - 1.
    private const SMALL_TOP = 181;
    private const SMALL_BASELINE = 259;
    private const SMALL_CENTER_X = 226;

    private var _timeFont as FontType = Graphics.FONT_NUMBER_THAI_HOT;
    private var _timeY as Number = 0; // drawText y: baseline - ascent
    private var _timeTop as Number = LARGE_TOP;
    private var _timeBaseline as Number = LARGE_BASELINE;
    private var _timeCenterX as Number = LARGE_CENTER_X;

    private var _isSleep as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        if (USE_SMALL) {
            var font = Graphics.getVectorFont({:face => "BionicMedium", :size => SMALL_SIZE});
            if (font != null) { _timeFont = font; }
            _timeTop = SMALL_TOP;
            _timeBaseline = SMALL_BASELINE;
            _timeCenterX = SMALL_CENTER_X;
        } else {
            var font = Graphics.getVectorFont({:face => "BionicBold", :size => LARGE_SIZE});
            if (font != null) { _timeFont = font; }
            _timeTop = LARGE_TOP;
            _timeBaseline = LARGE_BASELINE;
            _timeCenterX = LARGE_CENTER_X;
        }
        _timeY = _timeBaseline - Graphics.getFontAscent(_timeFont);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        // Always 24 h regardless of device setting; no leading zero on hours.
        var clock = System.getClockTime();
        var time = clock.hour.toString() + ":" + clock.min.format("%02d");
        dc.drawText(_timeCenterX, _timeY, _timeFont, time, Graphics.TEXT_JUSTIFY_CENTER);

        if (_isSleep) {
            // AMOLED burn-in protection for always-on mode: black out every
            // other pixel row over the digits (with a 1 px margin for their
            // anti-aliased edges), alternating each minute, so no pixel stays
            // lit longer than a minute (Garmin's limit is 3) and the lit area
            // stays far under 10 %.
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            var w = dc.getWidth();
            for (var y = _timeTop - 1 + clock.min % 2; y <= _timeBaseline; y += 2) {
                dc.drawLine(0, y, w, y);
            }
        }
    }

    function onEnterSleep() as Void {
        _isSleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _isSleep = false;
        WatchUi.requestUpdate();
    }
}
