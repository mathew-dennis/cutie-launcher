import QtQuick
import QtQuick.Controls
import QtQuick.Window
import Cutie
import Cutie.Wlc
import Cutie.Store
import Cutie.Desktopfileparser

CutieWindow {
    id: window
    width: 640
    height: 480
    visible: true
    title: qsTr("Launcher")

    CutieWlc { id: compositor }

    // The model is initially undefined
    property var allAppsModel: null

    CutieStore {
        id: favoriteStore
        appName: "cutie-launcher"
        storeName: "favoriteItems"
    }

    function saveFavoriteItem(name) {
        let data = favoriteStore.data;
        data[name] = name;
        favoriteStore.data = data;
    }

    Component.onCompleted: {
        console.log("launcher - Window loaded, initializing all apps model...")
        allAppsModel = CutieDesktopFileParser.fetchAllEntriesModel()
        console.log("launcher - Initialized with " + launchAppGrid.count + " apps")
        Qt.callLater(() => {
            console.log("launcher - initialized with " + launchAppGrid.count + " apps")
        })
    }

    GridView {
        id: launchAppGrid
        anchors.fill: parent
        model: allAppsModel
        cellWidth: width / Math.floor(width / 85)
        cellHeight: cellWidth
        
        reuseItems: true
        cacheBuffer: height > 0 ? Math.min(height / 2, 500) : 0
        
        // Pull-to-refresh logic
        property real tempContentY: 0
        property bool refreshing: false

        onAtYBeginningChanged: {
            if (atYBeginning) tempContentY = contentY
        }

        onContentYChanged: {
            if (atYBeginning) {
                if (Math.abs(tempContentY - contentY) > 30 && !refreshing) {
                    refreshing = true
                }
            }
        }

        onMovementEnded: {
            if (refreshing) {
                console.log("launcher - Refreshing all apps model...")
                allAppsModel = CutieDesktopFileParser.fetchAllEntriesModel()
                refreshing = false
            }
        }

        delegate: Item {
            property alias menu: menu
            CutieButton {
                id: appIconButton
                width: launchAppGrid.cellWidth
                height: width
                icon.name: model.icon
                icon.source: "file://" + model.icon
                icon.height: width / 2
                icon.width: height / 2
                background: null

                onClicked: compositor.execApp(model.exec)
                onPressAndHold: menu.open()
            }

            CutieMenu {
                id: menu
                width: window.width / 2
                CutieMenuItem {
                    text: qsTr("Add to favorites")
                    onTriggered: saveFavoriteItem(model.name)
                }

                CutieMenuItem {
                    text: qsTr("Open on external screen")
                    onTriggered: compositor.execApp(model.exec, "external")
                }
            }

            CutieLabel {
                anchors.bottom: appIconButton.bottom
                anchors.horizontalCenter: appIconButton.horizontalCenter
                text: model.name
                font.pixelSize: 12
                clip: true
                width: 2 * appIconButton.width / 3
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
