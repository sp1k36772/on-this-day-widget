import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

Item {
    id: configPage
    width: parent ? parent.width : 400
    height: col.implicitHeight + 40

    property bool cfg_showSelected
    property bool cfg_showEvents
    property bool cfg_showBirths
    property bool cfg_showDeaths

    Column {
        id: col
        x: 20
        y: 20
        spacing: 12
        width: parent.width - 40

        Text {
            text: "Visible tabs"
            font.bold: true
            font.pixelSize: 14
            color: palette.text
        }

        QQC2.CheckBox {
            text: "★ Highlights  (editor-curated, ~5–10 per day)"
            checked: cfg_showSelected
            onToggled: cfg_showSelected = checked
        }

        QQC2.CheckBox {
            text: "Events  (all historical events)"
            checked: cfg_showEvents
            onToggled: cfg_showEvents = checked
        }

        QQC2.CheckBox {
            text: "Births"
            checked: cfg_showBirths
            onToggled: cfg_showBirths = checked
        }

        QQC2.CheckBox {
            text: "Deaths"
            checked: cfg_showDeaths
            onToggled: cfg_showDeaths = checked
        }

        Text {
            text: "If all are unchecked, Highlights is shown as a fallback."
            font.italic: true
            font.pixelSize: 12
            color: palette.mid
            wrapMode: Text.WordWrap
            width: parent.width
        }
    }

    SystemPalette { id: palette }
}
