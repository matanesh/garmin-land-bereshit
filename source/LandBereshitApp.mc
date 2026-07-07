import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class LandBereshitApp extends Application.AppBase {
    public function initialize() { AppBase.initialize(); }

    public function getInitialView() as [Views] or [Views, InputDelegates] {
        var game = new LandBereshitGame();
        var view = new LandBereshitView(game);
        return [view, new LandBereshitDelegate(game, view)];
    }
}
