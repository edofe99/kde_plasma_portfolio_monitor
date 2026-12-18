pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: editor
    property string original: ""
    property string draft: ""
    property string fileError: ""
    property var portfolioFile: Plasmoid.internalAction("portfolioFile")
    property var portfolios: JSON.parse(draft || "[]")
    signal configurationChanged()
    property int selected: portfolios.length ? 0 : -1
    property int editingPosition: -1
    property var positions: selected >= 0 && selected < portfolios.length ? portfolios[selected].positions : []
    readonly property int numberWidth: Kirigami.Units.gridUnit * 7
    implicitWidth: Kirigami.Units.gridUnit * 32
    implicitHeight: Kirigami.Units.gridUnit * 24

    function save() {
        draft = JSON.stringify(portfolios)
        configurationChanged()
    }

    function saveConfig() {
        if (original && draft !== original && !portfolioFile.saving)
            portfolioFile.save(draft, original)
    }

    Component.onCompleted: portfolioFile.load()
    Connections {
        target: editor.portfolioFile
        function onLoaded(definitions, error) {
            editor.fileError = error
            if (error) return
            editor.draft = JSON.stringify(JSON.parse(definitions))
            editor.original = editor.draft
        }
        function onSaved(definitions, error) {
            editor.fileError = error
            if (error) editor.configurationChanged()
            else editor.original = definitions
        }
    }
    function openPosition(index) {
        editingPosition = index
        const p = index >= 0 ? positions[index] : null
        ticker.text = p ? p.ticker : ""
        average.text = p ? String(p.average_price) : ""
        shares.text = p ? String(p.shares) : ""
        positionDialog.open()
        ticker.forceActiveFocus()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing
        enabled: editor.original.length > 0 && !editor.portfolioFile.saving
        Kirigami.Heading { text: "Your portfolios"; level: 2 }
        QQC2.Label {
            text: editor.fileError || "Changes apply to every panel using this widget."
            color: editor.fileError ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
            Layout.fillWidth: true
            wrapMode: Text.Wrap
        }
        RowLayout {
            Layout.fillWidth: true
            QQC2.ComboBox {
                Layout.fillWidth: true
                model: editor.portfolios.map(p => p.name)
                currentIndex: editor.selected
                Accessible.name: "Portfolio"
                displayText: currentIndex < 0 ? "Choose a portfolio" : currentText
                onActivated: { editor.selected = currentIndex; positionsList.currentIndex = -1 }
            }
            QQC2.Button {
                text: "New…"
                icon.name: "list-add"
                onClicked: {
                    nameDialog.creating = true
                    portfolioName.text = ""
                    nameDialog.open()
                    portfolioName.forceActiveFocus()
                }
            }
            QQC2.Button {
                text: "Rename…"
                icon.name: "edit-rename"
                enabled: editor.selected >= 0
                onClicked: {
                    nameDialog.creating = false
                    portfolioName.text = editor.portfolios[editor.selected].name
                    nameDialog.open()
                    portfolioName.forceActiveFocus()
                }
            }
            QQC2.ToolButton {
                icon.name: "edit-delete"
                text: "Delete portfolio"
                display: QQC2.AbstractButton.IconOnly
                enabled: editor.selected >= 0
                onClicked: deletePortfolio.open()
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
            }
        }
    
        QQC2.Frame {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: Kirigami.Units.gridUnit * 10
            padding: 0
            background: Rectangle {
                color: Kirigami.Theme.backgroundColor
                border.color: Kirigami.Theme.disabledTextColor
                radius: Kirigami.Units.cornerRadius
                Kirigami.Theme.colorSet: Kirigami.Theme.View
                Kirigami.Theme.inherit: false
            }
            ColumnLayout {
                anchors.fill: parent
                spacing: 0
                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.largeSpacing
                    QQC2.Label { text: "Ticker"; Layout.fillWidth: true; color: Kirigami.Theme.disabledTextColor }
                    QQC2.Label { text: "Shares"; Layout.preferredWidth: editor.numberWidth; horizontalAlignment: Text.AlignRight; color: Kirigami.Theme.disabledTextColor }
                    QQC2.Label { text: "Average price"; Layout.preferredWidth: editor.numberWidth; horizontalAlignment: Text.AlignRight; color: Kirigami.Theme.disabledTextColor }
                }
                Kirigami.Separator { Layout.fillWidth: true }
                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
                    ListView {
                        id: positionsList
                        model: editor.positions
                        currentIndex: -1
                        delegate: QQC2.ItemDelegate {
                            id: position
                            required property var modelData
                            required property int index
                            width: ListView.view.width
                            highlighted: ListView.isCurrentItem
                            onClicked: positionsList.currentIndex = index
                            onDoubleClicked: editor.openPosition(index)
                            Accessible.name: modelData.ticker + ", " + modelData.shares + " shares, average price " + modelData.average_price
                            contentItem: RowLayout {
                                spacing: Kirigami.Units.largeSpacing
                                QQC2.Label { text: position.modelData.ticker; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                                QQC2.Label { text: String(position.modelData.shares); Layout.preferredWidth: editor.numberWidth; horizontalAlignment: Text.AlignRight }
                                QQC2.Label { text: String(position.modelData.average_price); Layout.preferredWidth: editor.numberWidth; horizontalAlignment: Text.AlignRight }
                            }
                        }
                        Kirigami.PlaceholderMessage {
                            anchors.centerIn: parent
                            width: parent.width - Kirigami.Units.largeSpacing * 4
                            visible: editor.positions.length === 0
                            text: editor.selected < 0 ? "Create your first portfolio" : "No positions yet"
                            explanation: editor.selected < 0 ? "Use New above to get started." : "Add a ticker, share count and average purchase price."
                        }
                    }
                }
                Kirigami.Separator { Layout.fillWidth: true }
                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: Kirigami.Units.smallSpacing
                    QQC2.Button { text: "Add position…"; icon.name: "list-add"; enabled: editor.selected >= 0; onClicked: editor.openPosition(-1) }
                    QQC2.Button { text: "Edit…"; icon.name: "document-edit"; enabled: positionsList.currentIndex >= 0; onClicked: editor.openPosition(positionsList.currentIndex) }
                    Item { Layout.fillWidth: true }
                    QQC2.Button {
                        text: "Remove"
                        icon.name: "list-remove"
                        enabled: positionsList.currentIndex >= 0
                        onClicked: {
                            editor.portfolios[editor.selected].positions.splice(positionsList.currentIndex, 1)
                            positionsList.currentIndex = -1
                            editor.save()
                        }
                    }
                }
            }
        }
        QQC2.Label {
            text: "Average prices use the ticker’s trading currency (EUR or USD).\nClick Apply to save your portfolio changes."
            color: Kirigami.Theme.disabledTextColor
            Layout.fillWidth: true
            wrapMode: Text.Wrap
        }
    
    }

    property QQC2.Dialog portfolioNameDialog: QQC2.Dialog {
        id: nameDialog
        property bool creating: true
        parent: QQC2.Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, Kirigami.Units.gridUnit * 22)
        modal: true
        title: creating ? "New portfolio" : "Rename portfolio"
        standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel
        onOpened: standardButton(QQC2.Dialog.Ok).enabled = Qt.binding(() => portfolioName.text.trim().length > 0)
        contentItem: Kirigami.FormLayout {
            QQC2.TextField { id: portfolioName; Kirigami.FormData.label: "Name:"; placeholderText: "e.g. Long-term savings"; Layout.fillWidth: true }
        }
        onAccepted: {
            if (creating) {
                editor.portfolios.push({name: portfolioName.text.trim(), positions: []})
                editor.save()
                editor.selected = editor.portfolios.length - 1
            } else {
                editor.portfolios[editor.selected].name = portfolioName.text.trim()
                editor.save()
            }
        }
    }
    property QQC2.Dialog deletePortfolioDialog: QQC2.Dialog {
        id: deletePortfolio
        parent: QQC2.Overlay.overlay
        anchors.centerIn: parent
        modal: true
        title: "Delete portfolio?"
        standardButtons: QQC2.Dialog.Yes | QQC2.Dialog.No
        QQC2.Label { text: "This removes the portfolio and all its positions." }
        onAccepted: {
            editor.portfolios.splice(editor.selected, 1)
            editor.selected = -1
            positionsList.currentIndex = -1
            editor.save()
            if (editor.portfolios.length) editor.selected = 0
        }
    }
    property QQC2.Dialog editPositionDialog: QQC2.Dialog {
        id: positionDialog
        parent: QQC2.Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, Kirigami.Units.gridUnit * 26)
        modal: true
        title: editor.editingPosition < 0 ? "Add position" : "Edit position"
        standardButtons: QQC2.Dialog.Save | QQC2.Dialog.Cancel
        readonly property real price: Number(average.text.replace(",", "."))
        readonly property real count: Number(shares.text.replace(",", "."))
        readonly property bool valid: ticker.text.trim().length > 0 && isFinite(price) && price > 0 && isFinite(count) && count > 0
        onOpened: standardButton(QQC2.Dialog.Save).enabled = Qt.binding(() => positionDialog.valid)
        contentItem: ColumnLayout {
            spacing: Kirigami.Units.largeSpacing
            Kirigami.FormLayout {
                Layout.fillWidth: true
                QQC2.TextField { id: ticker; Kirigami.FormData.label: "Ticker:"; placeholderText: "e.g. VWCE.MI"; Layout.fillWidth: true }
                QQC2.TextField { id: shares; Kirigami.FormData.label: "Shares:"; placeholderText: "e.g. 25"; Layout.fillWidth: true }
                QQC2.TextField { id: average; Kirigami.FormData.label: "Average price:"; placeholderText: "e.g. 141.19"; Layout.fillWidth: true }
            }
            QQC2.Label {
                Layout.fillWidth: true
                text: "Use the ticker’s trading currency for the price.\nShares and price must be greater than zero."
                color: Kirigami.Theme.disabledTextColor
                wrapMode: Text.Wrap
            }
        }
        onAccepted: {
            const position = {ticker: ticker.text.trim().toUpperCase(), average_price: price, shares: count}
            if (editor.editingPosition < 0) editor.portfolios[editor.selected].positions.push(position)
            else editor.portfolios[editor.selected].positions[editor.editingPosition] = position
            editor.save()
            positionsList.currentIndex = -1
        }
    }
}
