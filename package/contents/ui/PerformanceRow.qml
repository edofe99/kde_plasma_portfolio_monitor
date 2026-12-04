pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC

// Shared column widths keep portfolio totals and positions aligned.
RowLayout {
    id: row
    required property var monitor
    property var report
    property bool heading: false
    property bool portfolio: false
    readonly property int numberWidth: Kirigami.Units.gridUnit * 6
    readonly property real textSize: Math.max(10, Kirigami.Theme.defaultFont.pointSize)
    spacing: Kirigami.Units.largeSpacing

    ColumnLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: Kirigami.Units.gridUnit * 6
        spacing: 2
        PC.Label {
            Layout.fillWidth: true
            text: row.heading ? "Portfolio / position" : row.portfolio ? row.report.name : row.report.ticker
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.bold: !row.heading
            font.pointSize: row.textSize + (row.portfolio ? 2 : 0)
            color: row.heading ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.textColor
        }
        PC.Label {
            visible: !row.heading && (row.portfolio || !row.monitor.hidden)
            text: row.heading ? "" : row.portfolio
                ? row.report.positions.length + (row.report.positions.length === 1 ? " position" : " positions")
                : row.monitor.hidden ? "" : row.report.shares + " shares"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: row.textSize - 1
        }
    }
    PC.Label {
        visible: !row.monitor.hidden
        Layout.preferredWidth: row.numberWidth
        Layout.minimumWidth: row.numberWidth
        Layout.maximumWidth: row.numberWidth
        horizontalAlignment: Text.AlignRight
        text: row.heading ? "Value" : row.monitor.money(row.report.value, false)
        font.pointSize: row.textSize
        font.bold: row.portfolio
        color: row.heading ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.textColor
    }
    Repeater {
        model: ["day", "total"]
        delegate: ColumnLayout {
            id: metric
            required property string modelData
            readonly property real gain: row.heading ? 0 : modelData === "day" ? row.report.day_gain : row.report.gain
            readonly property real profit: row.heading ? 0 : modelData === "day" ? row.report.day_profit : row.report.profit
            Layout.preferredWidth: row.numberWidth
            Layout.minimumWidth: row.numberWidth
            Layout.maximumWidth: row.numberWidth
            spacing: 2
            PC.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: row.heading ? (metric.modelData === "day" ? "Today" : "Total") : row.monitor.percent(metric.gain)
                color: row.heading ? Kirigami.Theme.disabledTextColor
                    : metric.gain >= 0 ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                font.pointSize: row.textSize
                font.bold: !row.heading
            }
            PC.Label {
                visible: !row.heading && !row.monitor.hidden
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: row.heading ? "" : row.monitor.money(metric.profit, true)
                color: Kirigami.Theme.disabledTextColor
                font.pointSize: row.textSize - 1
            }
        }
    }
}
