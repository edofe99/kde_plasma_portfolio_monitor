import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_refreshMinutes: refresh.value
    property alias cfg_uvPath: uv.text

    QQC2.SpinBox {
        id: refresh
        Kirigami.FormData.label: "Refresh every:"
        from: 1
        to: 60
        textFromValue: function(value) { return value + (value === 1 ? " minute" : " minutes") }
        valueFromText: function(text) { return parseInt(text) }
    }
    QQC2.Label {
        text: "Quotes can also be refreshed from the widget’s toolbar."
        color: Kirigami.Theme.disabledTextColor
        Layout.fillWidth: true
        wrapMode: Text.Wrap
    }
    Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Advanced" }
    QQC2.TextField {
        id: uv
        Kirigami.FormData.label: "uv executable:"
        Layout.fillWidth: true
        placeholderText: "/home/edoardo/.local/bin/uv"
    }
    QQC2.Label {
        text: "Use uv from PATH, or enter its full executable path."
        color: Kirigami.Theme.disabledTextColor
        Layout.fillWidth: true
        wrapMode: Text.Wrap
    }
}
