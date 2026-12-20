pragma Singleton
import QtQuick

QtObject {
    id: root

    property string errorMessage: ""

    function open(url: string): bool {
        root.errorMessage = "";
        if (Qt.openUrlExternally(url))
            return true;
        root.errorMessage = "Could not ask the desktop to open your browser. "
                            + "Copy this address into your browser:\n" + url;
        return false;
    }
}
