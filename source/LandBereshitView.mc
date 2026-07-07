import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

const LB_COLOR_BG = 0x030611;
const LB_COLOR_STAR = 0xB8C7FF;
const LB_COLOR_DIM = 0x8795B8;
const LB_COLOR_TEXT = Graphics.COLOR_WHITE;
const LB_COLOR_CYAN = 0x00E5FF;
const LB_COLOR_BLUE = 0x0B5CFF;
const LB_COLOR_GREEN = 0x39FF88;
const LB_COLOR_GOLD = 0xF7C948;
const LB_COLOR_ORANGE = 0xFF8A00;
const LB_COLOR_RED = 0xFF355E;
const LB_COLOR_MOON = 0x6F7F99;
const LB_COLOR_MOON_DARK = 0x293246;

class LandBereshitView extends WatchUi.View {
    private var _game as LandBereshitGame;
    private var _timer as Timer.Timer;
    private var _running as Boolean = false;
    private var _vibeThrust as Array<Attention.VibeProfile>?;
    private var _vibeSuccess as Array<Attention.VibeProfile>?;
    private var _vibeCrash as Array<Attention.VibeProfile>?;

    public function initialize(game as LandBereshitGame) {
        View.initialize();
        _game = game; _timer = new Timer.Timer();
        if (Attention has :vibrate) {
            _vibeThrust = [new Attention.VibeProfile(20, 24)];
            _vibeSuccess = [new Attention.VibeProfile(35, 90), new Attention.VibeProfile(0, 60), new Attention.VibeProfile(45, 110)];
            _vibeCrash = [new Attention.VibeProfile(90, 170), new Attention.VibeProfile(0, 50), new Attention.VibeProfile(80, 130)];
        }
    }

    public function onShow() as Void { syncTimer(); }
    public function onHide() as Void { _game.pauseOrBack(); stopTimer(); }
    public function syncTimer() as Void { if (_game.state == LB_STATE_PLAYING) { if (!_running) { _timer.start(method(:onTick), _game.tickPeriod(), true); _running = true; } } else { stopTimer(); } }
    private function stopTimer() as Void { if (_running) { _timer.stop(); _running = false; } }
    public function onTick() as Void { var event = _game.tick(); if (event == LB_EVENT_THRUST) { fireVibe(_vibeThrust); } else if (event == LB_EVENT_SUCCESS) { fireVibe(_vibeSuccess); } else if (event == LB_EVENT_CRASH) { fireVibe(_vibeCrash); } syncTimer(); WatchUi.requestUpdate(); }
    private function fireVibe(profile as Array<Attention.VibeProfile>?) as Void { if (profile != null && (Attention has :vibrate) && System.getDeviceSettings().vibrateOn) { Attention.vibrate(profile); } }

    public function onUpdate(dc as Dc) as Void {
        dc.setColor(LB_COLOR_TEXT, LB_COLOR_BG); dc.clear();
        if (_game.state == LB_STATE_START) { drawStart(dc); return; }
        drawWorld(dc);
        if (_game.state == LB_STATE_PAUSED) { drawPanel(dc, "PAUSED", "START resume", "BACK title"); }
        else if (_game.state == LB_STATE_SUCCESS) { drawSuccess(dc); }
        else if (_game.state == LB_STATE_CRASH) { drawCrash(dc); }
    }

    private function drawWorld(dc as Dc) as Void { drawBackground(dc); drawTerrain(dc); drawPad(dc); drawLander(dc); drawHud(dc); drawWarnings(dc); }
    private function drawBackground(dc as Dc) as Void {
        dc.setColor(0x050B1D, Graphics.COLOR_TRANSPARENT); dc.fillRectangle(0, 0, 390, 160);
        dc.setColor(0x071225, Graphics.COLOR_TRANSPARENT); dc.fillRectangle(0, 160, 390, 130);
        dc.setColor(0x102E72, Graphics.COLOR_TRANSPARENT); dc.fillCircle(304, 70, 29);
        dc.setColor(0x1C9BFF, Graphics.COLOR_TRANSPARENT); dc.drawCircle(304, 70, 32); dc.drawCircle(304, 70, 34);
        dc.setColor(LB_COLOR_STAR, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(68, 56, 1); dc.fillCircle(102, 92, 2); dc.fillCircle(148, 42, 1); dc.fillCircle(208, 62, 1); dc.fillCircle(252, 116, 2); dc.fillCircle(342, 128, 1); dc.fillCircle(195, 24, 1);
        dc.setColor(LB_COLOR_BLUE, Graphics.COLOR_TRANSPARENT); dc.drawLine(57, 118, 92, 106); dc.drawLine(92, 106, 125, 122);
    }
    private function drawTerrain(dc as Dc) as Void {
        dc.setColor(LB_COLOR_MOON_DARK, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < LB_POINT_COUNT - 1; i++) {
            dc.fillPolygon([[_game.pointX(i), _game.pointY(i)], [_game.pointX(i + 1), _game.pointY(i + 1)], [_game.pointX(i + 1), 390], [_game.pointX(i), 390]]);
        }
        dc.setColor(LB_COLOR_MOON, Graphics.COLOR_TRANSPARENT);
        for (var j = 0; j < LB_POINT_COUNT - 1; j++) { dc.drawLine(_game.pointX(j), _game.pointY(j), _game.pointX(j + 1), _game.pointY(j + 1)); }
        dc.setColor(0x46536C, Graphics.COLOR_TRANSPARENT); dc.drawCircle(84, 350, 11); dc.drawCircle(304, 350, 8); dc.drawCircle(334, 332, 5);
    }
    private function drawPad(dc as Dc) as Void {
        var l = _game.padLeft(); var r = _game.padRight(); var y = _game.padY();
        dc.setColor(0x103B2B, Graphics.COLOR_TRANSPARENT); dc.fillRoundedRectangle(l, y - 5, r - l, 10, 3);
        dc.setColor(LB_COLOR_GREEN, Graphics.COLOR_TRANSPARENT); dc.drawLine(l, y - 6, r, y - 6); dc.drawLine(l, y + 5, r, y + 5);
        dc.setColor(LB_COLOR_CYAN, Graphics.COLOR_TRANSPARENT); dc.drawText((l + r) / 2, y + 18, Graphics.FONT_TINY, "PAD x" + (((390 - (r - l)) / 60) + 1), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
    private function drawLander(dc as Dc) as Void {
        var x = _game.x / LB_SCALE; var y = _game.y / LB_SCALE; var a = _game.angle;
        var rad = (a * Math.PI) / 180.0; var s = Math.sin(rad); var c = Math.cos(rad);
        var noseX = x + (s * 18).toNumber(); var noseY = y - (c * 18).toNumber();
        var leftX = x - (c * 12).toNumber() - (s * 10).toNumber(); var leftY = y - (s * 12).toNumber() + (c * 10).toNumber();
        var rightX = x + (c * 12).toNumber() - (s * 10).toNumber(); var rightY = y + (s * 12).toNumber() + (c * 10).toNumber();
        var baseX = x - (s * 3).toNumber(); var baseY = y + (c * 9).toNumber();
        if (_game.thrusting) { var flame = 14 + ((_game.animFrame() % 3) * 4); dc.setColor(LB_COLOR_ORANGE, Graphics.COLOR_TRANSPARENT); dc.fillPolygon([[baseX, baseY + flame], [leftX + 6, leftY], [rightX - 6, rightY]]); dc.setColor(LB_COLOR_GOLD, Graphics.COLOR_TRANSPARENT); dc.drawLine(baseX, baseY + flame + 4, baseX, baseY + 4); }
        dc.setColor(LB_COLOR_CYAN, Graphics.COLOR_TRANSPARENT); dc.drawCircle(x, y, 19);
        dc.setColor(LB_COLOR_TEXT, Graphics.COLOR_TRANSPARENT); dc.fillPolygon([[noseX, noseY], [leftX, leftY], [baseX, baseY], [rightX, rightY]]);
        dc.setColor(LB_COLOR_GOLD, Graphics.COLOR_TRANSPARENT); dc.drawLine(leftX, leftY, leftX - 7, leftY + 8); dc.drawLine(rightX, rightY, rightX + 7, rightY + 8);
        dc.setColor(LB_COLOR_CYAN, Graphics.COLOR_TRANSPARENT); dc.drawLine(noseX, noseY, baseX, baseY);
    }
    private function drawHud(dc as Dc) as Void {
        dc.setColor(LB_COLOR_TEXT, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 38, Graphics.FONT_TINY, "ALT " + _game.altitude() + "   FUEL " + _game.fuel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(LB_COLOR_DIM, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 60, Graphics.FONT_TINY, "V " + _game.verticalSpeed() + "  H " + _game.horizontalSpeed() + "  A " + _game.angle, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(_game.fuel < 25 ? LB_COLOR_ORANGE : LB_COLOR_GREEN, Graphics.COLOR_TRANSPARENT); dc.drawRectangle(96, 76, 198, 7); dc.fillRectangle(98, 78, (_game.fuel * 194) / 120, 3);
        dc.setColor(LB_COLOR_DIM, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 342, Graphics.FONT_TINY, "L" + _game.level + "  SCORE " + _game.score + "  BEST " + _game.highScore, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
    private function drawWarnings(dc as Dc) as Void {
        if (_game.state != LB_STATE_PLAYING) { return; }
        var msg = "";
        if (_game.fuel < 20) { msg = "LOW FUEL"; }
        if (_game.altitude() < 70 && _game.verticalSpeed() > _game.safeVy()) { msg = "TOO FAST"; }
        if (msg != "") { dc.setColor(LB_COLOR_ORANGE, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 104, Graphics.FONT_SMALL, msg, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); }
    }
    private function drawStart(dc as Dc) as Void {
        drawBackground(dc); drawTerrain(dc); drawPad(dc);
        dc.setColor(LB_COLOR_GOLD, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 91, Graphics.FONT_MEDIUM, "LAND", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(LB_COLOR_CYAN, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 121, Graphics.FONT_SMALL, "BERESHIT", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(LB_COLOR_TEXT, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 165, Graphics.FONT_TINY, "Land gently. Save fuel.", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(195, 202, Graphics.FONT_TINY, "UP/DOWN rotate", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.drawText(195, 224, Graphics.FONT_TINY, "START thrust / play", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.drawText(195, 246, Graphics.FONT_TINY, "BACK pause", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(LB_COLOR_DIM, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 338, Graphics.FONT_TINY, "Best " + _game.highScore, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
    private function drawPanel(dc as Dc, title as String, sub as String, sub2 as String) as Void { dc.setColor(0x000000, Graphics.COLOR_TRANSPARENT); dc.fillRoundedRectangle(48, 130, 294, 132, 18); dc.setColor(LB_COLOR_CYAN, Graphics.COLOR_TRANSPARENT); dc.drawRoundedRectangle(48, 130, 294, 132, 18); dc.setColor(LB_COLOR_TEXT, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 162, Graphics.FONT_MEDIUM, title, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.setColor(LB_COLOR_DIM, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 205, Graphics.FONT_TINY, sub, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.drawText(195, 228, Graphics.FONT_TINY, sub2, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); }
    private function drawSuccess(dc as Dc) as Void { dc.setColor(0x00150E, Graphics.COLOR_TRANSPARENT); dc.fillRoundedRectangle(40, 108, 310, 178, 18); dc.setColor(LB_COLOR_GREEN, Graphics.COLOR_TRANSPARENT); dc.drawRoundedRectangle(40, 108, 310, 178, 18); dc.drawCircle(195, 196, 88); dc.setColor(LB_COLOR_TEXT, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 138, Graphics.FONT_MEDIUM, "TOUCHDOWN!", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.drawText(195, 175, Graphics.FONT_SMALL, "Score " + _game.score, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.setColor(LB_COLOR_DIM, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 207, Graphics.FONT_TINY, "Fuel +" + _game.lastFuelBonus + "  Clean +" + _game.lastCleanBonus, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.drawText(195, 238, Graphics.FONT_TINY, "START next level", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); }
    private function drawCrash(dc as Dc) as Void { dc.setColor(0x180007, Graphics.COLOR_TRANSPARENT); dc.fillRoundedRectangle(42, 112, 306, 168, 18); dc.setColor(LB_COLOR_RED, Graphics.COLOR_TRANSPARENT); dc.drawRoundedRectangle(42, 112, 306, 168, 18); var bx = _game.x / LB_SCALE; var by = _game.y / LB_SCALE; dc.setColor(LB_COLOR_ORANGE, Graphics.COLOR_TRANSPARENT); dc.drawCircle(bx, by, 18 + (_game.animFrame() % 8)); dc.drawLine(bx - 22, by, bx + 22, by); dc.drawLine(bx, by - 22, bx, by + 22); dc.setColor(LB_COLOR_TEXT, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 144, Graphics.FONT_MEDIUM, "IMPACT!", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.drawText(195, 180, Graphics.FONT_SMALL, _game.crashReason, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); dc.setColor(LB_COLOR_DIM, Graphics.COLOR_TRANSPARENT); dc.drawText(195, 218, Graphics.FONT_TINY, "START retry level " + _game.level, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER); }
}
