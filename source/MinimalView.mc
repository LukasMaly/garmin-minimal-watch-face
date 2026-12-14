import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Minimal: just the time, inspired by the watch face of the Fenix 8's Sleep
// focus mode (Focus Modes > Sleep), with filled digits instead of outlines.
// White on black, redrawn once per minute, no timers, no animation, no
// sensors, no network.
//
// Font, size and position match that face pixel for pixel on the device:
// Bionic Bold, positioned by its baseline and centered as one string with the
// font's own tabular spacing. No built-in font preset has this size, hence
// the vector font. The constants below were measured on the watch itself;
// the simulator renders ~1 px differently.
class MinimalView extends WatchUi.WatchFace {

    // getVectorFont :size (ascent + descent); gives 103 px tall digits.
    private const TIME_SIZE = 204;
    // Digits span rows TIME_TOP..TIME_BASELINE - 1, centered ~5 px above
    // the screen center.
    private const TIME_TOP = 171;
    private const TIME_BASELINE = 274;
    // Horizontal center of the string, 1 px left of the screen center.
    private const TIME_CENTER_X = 226;

    private var _timeFont as FontType = Graphics.FONT_NUMBER_THAI_HOT;
    private var _timeY as Number = 0; // drawText y: baseline - ascent

    private var _isSleep as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        var font = Graphics.getVectorFont({:face => "BionicBold", :size => TIME_SIZE});
        if (font != null) { _timeFont = font; }
        _timeY = TIME_BASELINE - Graphics.getFontAscent(_timeFont);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        // Always 24 h regardless of device setting; no leading zero on hours.
        var clock = System.getClockTime();
        var time = clock.hour.toString() + ":" + clock.min.format("%02d");
        dc.drawText(TIME_CENTER_X, _timeY, _timeFont, time, Graphics.TEXT_JUSTIFY_CENTER);

        if (_isSleep) {
            // AMOLED burn-in protection for always-on mode: black out every
            // other pixel row over the digits (with a 1 px margin for their
            // anti-aliased edges), alternating each minute, so no pixel stays
            // lit longer than a minute (Garmin's limit is 3) and the lit area
            // stays far under 10 %.
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            var w = dc.getWidth();
            for (var y = TIME_TOP - 1 + clock.min % 2; y <= TIME_BASELINE; y += 2) {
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
