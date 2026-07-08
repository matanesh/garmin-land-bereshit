import Toybox.Application.Storage;
import Toybox.Lang;

const LB_STATE_START = 0;
const LB_STATE_PLAYING = 1;
const LB_STATE_PAUSED = 2;
const LB_STATE_SUCCESS = 3;
const LB_STATE_CRASH = 4;

const LB_EVENT_NONE = 0;
const LB_EVENT_THRUST = 1;
const LB_EVENT_SUCCESS = 2;
const LB_EVENT_CRASH = 3;

const LB_SCREEN_W = 390;
const LB_SCREEN_H = 390;
const LB_SAFE_LEFT = 38;
const LB_SAFE_RIGHT = 352;
const LB_SAFE_TOP = 34;
const LB_SAFE_BOTTOM = 354;
const LB_SCALE = 10;
const LB_TICK_MS = 50;
const LB_POINT_COUNT = 10;
const LB_STORAGE_KEY = "lbHighScore";

class LandBereshitGame {
    public var state as Number = LB_STATE_START;
    public var level as Number = 1;
    public var score as Number = 0;
    public var highScore as Number = 0;
    public var fuel as Number = 100;
    public var x as Number = 1950;
    public var y as Number = 760;
    public var vx as Number = 0;
    public var vy as Number = 0;
    public var angle as Number = 0;
    public var crashReason as String = "";
    public var lastFuelBonus as Number = 0;
    public var lastCleanBonus as Number = 0;
    public var isNewHighScore as Boolean = false;
    public var thrusting as Boolean = false;

    private var _leftHeld as Boolean = false;
    private var _rightHeld as Boolean = false;
    private var _thrustHeld as Boolean = false;
    private var _lastThrustHeld as Boolean = false;
    private var _tapThrustTicks as Number = 0;
    private var _rotVel as Number = 0;
    private var _tick as Number = 0;
    private var _anim as Number = 0;
    private var _tx as Array<Number> = new [LB_POINT_COUNT] as Array<Number>;
    private var _ty as Array<Number> = new [LB_POINT_COUNT] as Array<Number>;
    private var _padLeft as Number = 142;
    private var _padRight as Number = 248;
    private var _padY as Number = 318;
    private var _gravity as Number = 2;
    private var _thrustPower as Number = 5;
    private var _fuelBurn as Number = 1;
    private var _rotationSpeed as Number = 4;
    private var _safeVy as Number = 13;
    private var _safeVx as Number = 11;
    private var _safeAngle as Number = 11;
    private var _padBonus as Number = 1;

    public function initialize() {
        readHighScore();
        for (var i = 0; i < LB_POINT_COUNT; i++) { _tx[i] = 0; _ty[i] = 330; }
        setupLevel(1);
        state = LB_STATE_START;
    }

    private function readHighScore() as Void { var saved = Storage.getValue(LB_STORAGE_KEY); if (saved instanceof Number) { highScore = saved; } }
    private function saveHighScore() as Void { try { Storage.setValue(LB_STORAGE_KEY, highScore); } catch (e) { } }

    public function startOrAdvance() as Number {
        if (state == LB_STATE_START) { level = 1; score = 0; isNewHighScore = false; setupLevel(level); state = LB_STATE_PLAYING; return LB_EVENT_NONE; }
        if (state == LB_STATE_PAUSED) { state = LB_STATE_PLAYING; return LB_EVENT_NONE; }
        if (state == LB_STATE_SUCCESS) { level += 1; setupLevel(level); state = LB_STATE_PLAYING; return LB_EVENT_NONE; }
        if (state == LB_STATE_CRASH) { setupLevel(level); state = LB_STATE_PLAYING; return LB_EVENT_NONE; }
        return LB_EVENT_NONE;
    }

    public function pauseOrBack() as Boolean { if (state == LB_STATE_PLAYING) { state = LB_STATE_PAUSED; return true; } if (state == LB_STATE_PAUSED) { state = LB_STATE_START; return true; } return false; }
    public function setLeft(held as Boolean) as Void { _leftHeld = held; }
    public function setRight(held as Boolean) as Void { _rightHeld = held; }
    public function setThrust(held as Boolean) as Void { _thrustHeld = held; }
    public function tapRotate(dir as Number) as Void { if (state == LB_STATE_PLAYING) { _rotVel += dir; limitRotVel(); } }
    public function tapThrust() as Void { if (state == LB_STATE_PLAYING && fuel > 0) { _tapThrustTicks = 2; } }

    private function setupLevel(lvl as Number) as Void {
        var tier = ((lvl - 1) % 3) + 1;
        fuel = tier == 1 ? 120 : (tier == 2 ? 100 : 82);
        _gravity = tier == 1 ? 2 : (tier == 2 ? 3 : 3);
        _thrustPower = tier == 1 ? 6 : 6;
        _fuelBurn = tier == 1 ? 1 : (tier == 2 ? 1 : 2);
        _rotationSpeed = tier == 1 ? 3 : (tier == 2 ? 3 : 4);
        _safeVy = tier == 1 ? 90 : (tier == 2 ? 76 : 64);
        _safeVx = tier == 1 ? 24 : (tier == 2 ? 20 : 16);
        _safeAngle = tier == 1 ? 16 : (tier == 2 ? 13 : 10);
        _padBonus = tier == 1 ? 1 : (tier == 2 ? 2 : 3);
        _tick = 0; _anim = 0; _leftHeld = false; _rightHeld = false; _thrustHeld = false; _lastThrustHeld = false; _tapThrustTicks = 0; _rotVel = 0; thrusting = false;
        x = 1950; y = 700; vx = (tier == 1 ? 4 : (tier == 2 ? -8 : 11)); vy = 0; angle = 0; crashReason = ""; lastFuelBonus = 0; lastCleanBonus = 0;
        buildTerrain(tier);
    }

    private function buildTerrain(tier as Number) as Void {
        if (tier == 1) {
            _padLeft = 130; _padRight = 260; _padY = 320;
            setPoint(0, 34, 336); setPoint(1, 72, 330); setPoint(2, 112, 338); setPoint(3, _padLeft, _padY); setPoint(4, _padRight, _padY); setPoint(5, 286, 338); setPoint(6, 316, 326); setPoint(7, 344, 340); setPoint(8, 360, 348); setPoint(9, 372, 352);
        } else if (tier == 2) {
            _padLeft = 156; _padRight = 236; _padY = 310;
            setPoint(0, 30, 340); setPoint(1, 64, 320); setPoint(2, 104, 350); setPoint(3, 136, 330); setPoint(4, _padLeft, _padY); setPoint(5, _padRight, _padY); setPoint(6, 268, 342); setPoint(7, 306, 324); setPoint(8, 344, 350); setPoint(9, 368, 344);
        } else {
            _padLeft = 186; _padRight = 244; _padY = 300;
            setPoint(0, 28, 346); setPoint(1, 58, 314); setPoint(2, 96, 354); setPoint(3, 132, 316); setPoint(4, 166, 342); setPoint(5, _padLeft, _padY); setPoint(6, _padRight, _padY); setPoint(7, 282, 352); setPoint(8, 326, 318); setPoint(9, 370, 346);
        }
    }
    private function setPoint(i as Number, px as Number, py as Number) as Void { _tx[i] = px; _ty[i] = py; }

    public function tick() as Number {
        if (state != LB_STATE_PLAYING) { return LB_EVENT_NONE; }
        _tick += 1; _anim = (_anim + 1) % 1000;
        var rotInput = 0;
        if (_leftHeld && !_rightHeld) { rotInput = -1; }
        if (_rightHeld && !_leftHeld) { rotInput = 1; }
        if (rotInput != 0) {
            _rotVel += rotInput;
            limitRotVel();
        } else {
            _rotVel = (_rotVel * 2) / 3;
            if (abs(_rotVel) <= 1) { _rotVel = 0; }
        }
        angle += _rotVel;
        clampAngle();

        vy += _gravity;
        thrusting = false;
        var event = LB_EVENT_NONE;
        var applyingThrust = _thrustHeld || _tapThrustTicks > 0;
        if (applyingThrust && fuel > 0) {
            thrusting = true;
            fuel -= _fuelBurn; if (fuel < 0) { fuel = 0; }
            var absAng = abs(angle); if (absAng > 60) { absAng = 60; }
            vy -= _thrustPower - ((absAng * _thrustPower) / 100);
            vx += (angle * _thrustPower) / 70;
            if (!_lastThrustHeld) { event = LB_EVENT_THRUST; }
        }
        vx = (vx * 31) / 32;
        if (_tapThrustTicks > 0) { _tapThrustTicks -= 1; }
        _lastThrustHeld = applyingThrust;
        x += vx; y += vy;
        if (x < LB_SAFE_LEFT * LB_SCALE || x > LB_SAFE_RIGHT * LB_SCALE) { crash("Off course"); return LB_EVENT_CRASH; }
        var px = x / LB_SCALE;
        var py = y / LB_SCALE;
        var ground = terrainYAt(px);
        if (py + 14 >= ground) { return resolveTouchdown(px, ground); }
        if (y < LB_SAFE_TOP * LB_SCALE) { y = LB_SAFE_TOP * LB_SCALE; vy = 0; }
        return event;
    }

    private function resolveTouchdown(px as Number, ground as Number) as Number {
        y = (ground - 14) * LB_SCALE;
        var onPad = px >= _padLeft && px <= _padRight;
        var avx = abs(vx); var avy = abs(vy); var aa = abs(angle);
        if (onPad && avy <= _safeVy && avx <= _safeVx && aa <= _safeAngle) {
            scoreLanding(avy, avx, aa); state = LB_STATE_SUCCESS; _leftHeld = false; _rightHeld = false; _thrustHeld = false; _tapThrustTicks = 0; thrusting = false; return LB_EVENT_SUCCESS;
        }
        if (!onPad) { crash("Missed pad V" + avy + " H" + avx + " A" + aa); }
        else if (avy > _safeVy) { crash("Too fast V" + avy + "/" + _safeVy); }
        else if (avx > _safeVx) { crash("Side drift H" + avx + "/" + _safeVx); }
        else { crash("Bad angle A" + aa + "/" + _safeAngle); }
        return LB_EVENT_CRASH;
    }

    private function scoreLanding(avy as Number, avx as Number, aa as Number) as Void {
        lastFuelBonus = fuel * 4;
        var smooth = (_safeVy - avy) + (_safeVx - avx) + (_safeAngle - aa);
        if (smooth < 0) { smooth = 0; }
        lastCleanBonus = smooth * 8;
        score += 500 + (_padBonus * 250) + lastFuelBonus + lastCleanBonus;
        if (score > highScore) { highScore = score; isNewHighScore = true; saveHighScore(); }
    }
    private function crash(reason as String) as Void { crashReason = reason; state = LB_STATE_CRASH; _leftHeld = false; _rightHeld = false; _thrustHeld = false; _tapThrustTicks = 0; _rotVel = 0; thrusting = false; }
    private function limitRotVel() as Void { if (_rotVel < -_rotationSpeed) { _rotVel = -_rotationSpeed; } if (_rotVel > _rotationSpeed) { _rotVel = _rotationSpeed; } }
    private function clampAngle() as Void { if (angle < -75) { angle = -75; } if (angle > 75) { angle = 75; } }
    private function abs(v as Number) as Number { return v < 0 ? -v : v; }

    public function terrainYAt(px as Number) as Number {
        for (var i = 0; i < LB_POINT_COUNT - 1; i++) {
            if (px >= _tx[i] && px <= _tx[i + 1]) {
                var dx = _tx[i + 1] - _tx[i]; if (dx == 0) { return _ty[i]; }
                return _ty[i] + (((px - _tx[i]) * (_ty[i + 1] - _ty[i])) / dx);
            }
        }
        return _ty[LB_POINT_COUNT - 1];
    }

    public function altitude() as Number { var alt = (terrainYAt(x / LB_SCALE) * LB_SCALE - y) / LB_SCALE; if (alt < 0) { alt = 0; } return alt; }
    public function verticalSpeed() as Number { return vy; }
    public function horizontalSpeed() as Number { return vx; }
    public function tickPeriod() as Number { return LB_TICK_MS; }
    public function animFrame() as Number { return _anim; }
    public function pointX(i as Number) as Number { return _tx[i]; }
    public function pointY(i as Number) as Number { return _ty[i]; }
    public function pointCount() as Number { return LB_POINT_COUNT; }
    public function padLeft() as Number { return _padLeft; }
    public function padRight() as Number { return _padRight; }
    public function padY() as Number { return _padY; }
    public function safeVy() as Number { return _safeVy; }
    public function safeVx() as Number { return _safeVx; }
    public function safeAngle() as Number { return _safeAngle; }
}
