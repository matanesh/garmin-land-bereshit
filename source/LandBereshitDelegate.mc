import Toybox.Lang;
import Toybox.WatchUi;

class LandBereshitDelegate extends WatchUi.InputDelegate {
    private var _game as LandBereshitGame;
    private var _view as LandBereshitView;

    public function initialize(game as LandBereshitGame, view as LandBereshitView) {
        InputDelegate.initialize();
        _game = game; _view = view;
    }

    public function onKey(evt as KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            if (_game.state == LB_STATE_PLAYING) { _game.tapThrust(); }
            else { _game.startOrAdvance(); _view.syncTimer(); }
            WatchUi.requestUpdate(); return true;
        }
        if (key == WatchUi.KEY_UP) { _game.tapRotate(-1); WatchUi.requestUpdate(); return true; }
        if (key == WatchUi.KEY_DOWN) { _game.tapRotate(1); WatchUi.requestUpdate(); return true; }
        if (key == WatchUi.KEY_ESC) { var handled = _game.pauseOrBack(); _view.syncTimer(); WatchUi.requestUpdate(); return handled; }
        return false;
    }

    public function onKeyPressed(evt as KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_UP) { _game.setLeft(true); return true; }
        if (key == WatchUi.KEY_DOWN) { _game.setRight(true); return true; }
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            if (_game.state == LB_STATE_PLAYING) { _game.setThrust(true); }
            else { _game.startOrAdvance(); _view.syncTimer(); WatchUi.requestUpdate(); }
            return true;
        }
        if (key == WatchUi.KEY_ESC) { var handled = _game.pauseOrBack(); _view.syncTimer(); WatchUi.requestUpdate(); return handled; }
        return false;
    }

    public function onKeyReleased(evt as KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_UP) { _game.setLeft(false); return true; }
        if (key == WatchUi.KEY_DOWN) { _game.setRight(false); return true; }
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) { _game.setThrust(false); return true; }
        return false;
    }

    public function onSelect() as Boolean { _game.startOrAdvance(); _view.syncTimer(); WatchUi.requestUpdate(); return true; }
    public function onBack() as Boolean { var handled = _game.pauseOrBack(); _view.syncTimer(); WatchUi.requestUpdate(); return handled; }
}
