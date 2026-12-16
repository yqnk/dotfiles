import "components"
import "utils"
import "../../utils"

import QtQuick

Row {
    id: midSection
    anchors.verticalCenter: parent.verticalCenter
    spacing: 0

    property var barWindow

    // TODO: le calendar LINK AVEC MON GOOGLE CALENDAR ??

    BarRect {
        Clock {}
    }

    // TODO: mpris ?
}
