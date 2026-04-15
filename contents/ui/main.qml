import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    // ── State ──────────────────────────────────────────────────────────────
    property var allData: ({ selected: [], events: [], births: [], deaths: [] })
    property string statusText: "Loading…"
    property bool loading: true
    property string todayLabel: ""
    property int activeTab: 0

    // Computed directly so QML tracks each Plasmoid.configuration.* dependency
    property var visibleTabs: {
        var cfg = Plasmoid.configuration
        var result = []
        if (cfg.showSelected) result.push({ key: "selected", label: "★ Highlights" })
        if (cfg.showEvents)   result.push({ key: "events",   label: "Events"        })
        if (cfg.showBirths)   result.push({ key: "births",   label: "Births"        })
        if (cfg.showDeaths)   result.push({ key: "deaths",   label: "Deaths"        })
        // Always show at least Highlights
        if (result.length === 0) result.push({ key: "selected", label: "★ Highlights" })
        return result
    }

    // Clamp activeTab when visible tabs change
    onVisibleTabsChanged: {
        if (activeTab >= visibleTabs.length) activeTab = 0
    }

    property var currentList: {
        if (visibleTabs.length === 0) return []
        var key = visibleTabs[activeTab] ? visibleTabs[activeTab].key : "selected"
        return allData[key] || []
    }

    // ── Fetch on startup and once per day ──────────────────────────────────
    Component.onCompleted: fetchEvents()

    Timer {
        interval: 60 * 60 * 1000
        repeat: true
        running: true
        onTriggered: {
            var label = Qt.formatDate(new Date(), "MMMM d")
            if (label !== root.todayLabel) fetchEvents()
        }
    }

    function fetchEvents() {
        var d = new Date()
        root.todayLabel = Qt.formatDate(d, "MMMM d")
        var month = String(d.getMonth() + 1).padStart(2, "0")
        var day   = String(d.getDate()).padStart(2, "0")

        // The "all" endpoint returns selected, events, births, deaths, holidays together
        var url = "https://api.wikimedia.org/feed/v1/wikipedia/en/onthisday/all/"
                  + month + "/" + day

        root.loading = true
        root.statusText = "Loading…"
        root.allData = { selected: [], events: [], births: [], deaths: [] }

        var xhr = new XMLHttpRequest()
        xhr.open("GET", url)
        xhr.setRequestHeader("Accept", "application/json")
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            root.loading = false
            if (xhr.status !== 200) {
                root.statusText = "Error " + xhr.status
                return
            }
            try {
                var data = JSON.parse(xhr.responseText)
                function sorted(arr) {
                    if (!arr) return []
                    var copy = arr.slice()
                    copy.sort(function (a, b) { return (b.year || 0) - (a.year || 0) })
                    return copy
                }
                root.allData = {
                    selected: sorted(data.selected),
                    events:   sorted(data.events),
                    births:   sorted(data.births),
                    deaths:   sorted(data.deaths)
                }
                root.statusText = ""
            } catch (e) {
                root.statusText = "Parse error"
            }
        }
        xhr.send()
    }

    // ── Compact representation ─────────────────────────────────────────────
    compactRepresentation: Item {
        implicitWidth: Kirigami.Units.iconSizes.medium
        implicitHeight: Kirigami.Units.iconSizes.medium

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.medium
            height: Kirigami.Units.iconSizes.medium
            source: "view-calendar-day"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // ── Full representation (popup) ────────────────────────────────────────
    fullRepresentation: Item {
        Layout.minimumWidth:  Kirigami.Units.gridUnit * 22
        Layout.minimumHeight: Kirigami.Units.gridUnit * 28
        Layout.preferredWidth:  Kirigami.Units.gridUnit * 24
        Layout.preferredHeight: Kirigami.Units.gridUnit * 34

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: 0

            // ── Header ────────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Kirigami.Icon {
                    source: "view-calendar-day"
                    width:  Kirigami.Units.iconSizes.small
                    height: Kirigami.Units.iconSizes.small
                }

                PlasmaComponents.Label {
                    text: "On This Day — " + root.todayLabel
                    font.bold: true
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                PlasmaComponents.ToolButton {
                    icon.name: "view-refresh"
                    QQC2.ToolTip.text: "Refresh"
                    QQC2.ToolTip.visible: hovered
                    onClicked: root.fetchEvents()
                }
            }

            Kirigami.Separator { Layout.fillWidth: true }

            // ── Tab bar ───────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 0
                visible: root.visibleTabs.length > 1

                Repeater {
                    model: root.visibleTabs
                    PlasmaComponents.ToolButton {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        text: modelData.label
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.8
                        checkable: true
                        checked: root.activeTab === index
                        onClicked: root.activeTab = index
                    }
                }
            }

            Kirigami.Separator { Layout.fillWidth: true }

            // ── Status label ──────────────────────────────────────────────
            PlasmaComponents.Label {
                visible: root.statusText !== ""
                text: root.statusText
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                color: root.loading ? Kirigami.Theme.disabledTextColor
                                    : Kirigami.Theme.negativeTextColor
            }

            // ── Event list ────────────────────────────────────────────────
            QQC2.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth

                ListView {
                    id: listView
                    model: root.currentList
                    spacing: 0
                    clip: true

                    delegate: QQC2.ItemDelegate {
                        required property var modelData
                        required property int index

                        width: listView.width

                        contentItem: ColumnLayout {
                            spacing: 2

                            PlasmaComponents.Label {
                                text: modelData.year !== undefined ? String(modelData.year) : ""
                                font.bold: true
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.8
                                color: Kirigami.Theme.highlightColor
                            }

                            PlasmaComponents.Label {
                                text: modelData.text || ""
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.9
                            }
                        }

                        background: Rectangle {
                            color: index % 2 === 0 ? "transparent"
                                                   : Qt.rgba(Kirigami.Theme.textColor.r,
                                                             Kirigami.Theme.textColor.g,
                                                             Kirigami.Theme.textColor.b,
                                                             0.04)
                        }
                    }

                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        visible: !root.loading && root.currentList.length === 0 && root.statusText === ""
                        text: "No entries found"
                        color: Kirigami.Theme.disabledTextColor
                    }
                }
            }

            // ── Footer ────────────────────────────────────────────────────
            PlasmaComponents.Label {
                visible: root.currentList.length > 0
                text: root.currentList.length + " entries"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.8
                color: Kirigami.Theme.disabledTextColor
                Layout.alignment: Qt.AlignRight
            }
        }
    }
}
