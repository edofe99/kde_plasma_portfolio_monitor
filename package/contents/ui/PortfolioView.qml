pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import org.kde.plasma.extras as PlasmaExtras

PlasmaExtras.Representation {
    id: view
    required property var monitor
    readonly property int margin: Kirigami.Units.largeSpacing * 2
    implicitWidth: Kirigami.Units.gridUnit * 35
    implicitHeight: Layout.preferredHeight
    collapseMarginsHint: true
    Layout.minimumWidth: Kirigami.Units.gridUnit * 30
    Layout.preferredWidth: Kirigami.Units.gridUnit * 35
    Layout.minimumHeight: Kirigami.Units.gridUnit * 16
    Layout.preferredHeight: Math.min(Kirigami.Units.gridUnit * 34, Math.max(320, body.implicitHeight + header.implicitHeight + footer.implicitHeight))

    header: PlasmaExtras.PlasmoidHeading {
        leftPadding: view.margin
        rightPadding: view.margin
        topPadding: Kirigami.Units.largeSpacing
        bottomPadding: Kirigami.Units.largeSpacing
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing
            PC.Label { text: "Portfolios"; font.pointSize: Math.max(10, Kirigami.Theme.defaultFont.pointSize) + 4; font.bold: true; Layout.fillWidth: true }
            PC.BusyIndicator {
                visible: view.monitor.busy
                running: visible
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
            }
            PC.ToolButton {
                icon.name: view.monitor.hidden ? "view-visible" : "view-hidden"
                text: view.monitor.hidden ? "Show amounts" : "Hide amounts"
                display: QQC2.AbstractButton.IconOnly
                onClicked: view.monitor.hidden = !view.monitor.hidden
                PC.ToolTip.text: text
                PC.ToolTip.visible: hovered
                PC.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
            PC.ToolButton {
                icon.name: "view-refresh"
                text: "Refresh"
                display: QQC2.AbstractButton.IconOnly
                enabled: !view.monitor.busy
                onClicked: view.monitor.refresh()
                PC.ToolTip.text: text
                PC.ToolTip.visible: hovered
                PC.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
            PC.ToolButton {
                icon.name: "application-menu"
                text: "Portfolio menu"
                display: QQC2.AbstractButton.IconOnly
                onClicked: menu.open()
                PC.ToolTip.text: text
                PC.ToolTip.visible: hovered
                PC.ToolTip.delay: Kirigami.Units.toolTipDelay
                PC.Menu {
                    id: menu
                    PC.MenuItem { text: "Manage portfolios…"; icon.name: "configure"; onTriggered: view.monitor.configure() }
                }
            }
        }
    }

    contentItem: PC.ScrollView {
        id: scroll
        contentWidth: availableWidth
        PC.ScrollBar.horizontal.policy: PC.ScrollBar.AlwaysOff
        clip: true
        ColumnLayout {
            id: body
            width: scroll.availableWidth
            spacing: Kirigami.Units.largeSpacing
            Item { Layout.preferredHeight: Kirigami.Units.smallSpacing }
            Kirigami.InlineMessage {
                Layout.fillWidth: true
                Layout.leftMargin: view.margin
                Layout.rightMargin: view.margin
                visible: view.monitor.error.length > 0
                type: Kirigami.MessageType.Error
                text: "Refresh failed. " + (view.monitor.updated ? "Showing last successful data. " : "") + view.monitor.error
            }
            PerformanceRow {
                Layout.fillWidth: true
                Layout.leftMargin: view.margin + Kirigami.Units.largeSpacing
                Layout.rightMargin: view.margin + Kirigami.Units.largeSpacing
                monitor: view.monitor
                heading: true
                visible: view.monitor.portfolios.length > 0
            }
            Repeater {
                model: view.monitor.portfolios
                delegate: ColumnLayout {
                    id: group
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.leftMargin: view.margin
                    Layout.rightMargin: view.margin
                    spacing: 0
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: summary.implicitHeight + Kirigami.Units.largeSpacing * 2
                        radius: Kirigami.Units.cornerRadius
                        color: Qt.alpha(Kirigami.Theme.textColor, 0.07)
                        PerformanceRow {
                            id: summary
                            anchors.fill: parent
                            anchors.margins: Kirigami.Units.largeSpacing
                            monitor: view.monitor
                            report: group.modelData
                            portfolio: true
                        }
                    }
                    Repeater {
                        model: group.modelData.positions
                        delegate: ColumnLayout {
                            id: position
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            spacing: 0
                            PerformanceRow {
                                Layout.fillWidth: true
                                Layout.margins: Kirigami.Units.largeSpacing
                                monitor: view.monitor
                                report: position.modelData
                            }
                            Kirigami.Separator {
                                Layout.fillWidth: true
                                Layout.leftMargin: Kirigami.Units.largeSpacing
                                Layout.rightMargin: Kirigami.Units.largeSpacing
                                visible: position.index < group.modelData.positions.length - 1
                                opacity: 0.5
                            }
                        }
                    }
                    PC.Label {
                        visible: group.modelData.positions.length === 0
                        text: "No positions yet"
                        color: Kirigami.Theme.disabledTextColor
                        Layout.margins: Kirigami.Units.largeSpacing
                    }
                }
            }
            PlasmaExtras.PlaceholderMessage {
                Layout.fillWidth: true
                Layout.margins: view.margin
                visible: !view.monitor.busy && !view.monitor.error && view.monitor.portfolios.length === 0
                iconName: "office-chart-line"
                text: "No portfolios yet"
                explanation: "Create a portfolio and add your first position."
                helpfulAction: QQC2.Action { text: "Add a portfolio…"; onTriggered: view.monitor.configure() }
            }
            Item { Layout.preferredHeight: Kirigami.Units.smallSpacing }
        }
    }
    footer: PlasmaExtras.PlasmoidHeading {
        position: QQC2.ToolBar.Footer
        leftPadding: view.margin
        rightPadding: view.margin
        topPadding: Kirigami.Units.largeSpacing
        bottomPadding: Kirigami.Units.largeSpacing
        contentItem: RowLayout {
            PC.Label {
                Layout.fillWidth: true
                text: view.monitor.busy ? "Updating quotes…" : view.monitor.updated ? "Updated " + view.monitor.updated : "Waiting for quotes"
                color: Kirigami.Theme.disabledTextColor
                font.pointSize: Math.max(9, Kirigami.Theme.defaultFont.pointSize - 1)
            }
            PC.Label { text: view.monitor.hidden ? "Amounts hidden" : "Values in EUR"; color: Kirigami.Theme.disabledTextColor; font.pointSize: Math.max(9, Kirigami.Theme.defaultFont.pointSize - 1) }
        }
    }
}
