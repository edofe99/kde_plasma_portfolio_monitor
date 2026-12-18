pragma ComponentBehavior: Bound
import QtQml
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

// The panel owns file operations so clicking OK can safely close the editor.
PlasmaCore.Action {
    id: file
    readonly property string script: shellQuote(decodeURIComponent(
        Qt.resolvedUrl("../code/ptf_monitor.py").toString().replace(/^file:\/\//, "")))
    readonly property string readCommand: "python3 " + script + " --read"
    property string pending: ""
    readonly property bool saving: pending.length > 0
    property string saveError: ""
    signal loaded(string definitions, string error)
    signal saved(string definitions, string error)

    function shellQuote(text) { return "'" + String(text).replace(/'/g, "'\\''") + "'" }
    function load() { runner.connectSource(readCommand) }
    function save(draft, original) {
        pending = draft
        runner.connectSource("python3 " + script + " --save " + shellQuote(draft)
            + " --original " + shellQuote(original))
    }

    readonly property Plasma5Support.DataSource runner: Plasma5Support.DataSource {
        engine: "executable"
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
            const error = data["exit code"] === 0 ? "" : (data.stderr.trim() || "Could not access portfolios.json.")
            if (sourceName === file.readCommand) {
                file.loaded(data.stdout, error)
            } else {
                const definitions = file.pending
                file.pending = ""
                file.saveError = error ? "Portfolio save failed. " + error : ""
                file.saved(definitions, file.saveError)
            }
        }
    }
}
