import SleexUiKit.Appearance
import SleexUiKit.Functions
import Qt5Compat.GraphicalEffects
import Qt.labs.platform
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Widgets

IconImage {
    id: root
    property string url
    property string displayText

    property real size: 32
    property string faviconDownloadPath: `${FileUtils.trimFileProtocol(StandardPaths.writableLocation(StandardPaths.GenericCacheLocation).toString())}/sleex/media/favicons`
    property string rawDomain: (url.includes("vertexaisearch") ? displayText : StringUtils.getDomain(url)).toLowerCase()
    property string domainName: /^[a-z0-9.-]+$/.test(rawDomain) ? rawDomain : ""
    property string faviconUrl: `https://www.google.com/s2/favicons?domain=${domainName}&sz=32`
    property string fileName: `${domainName}.ico`
    property string faviconFilePath: `${faviconDownloadPath}/${fileName}`
    property string urlToLoad

    Process {
        id: faviconDownloadProcess
        running: false
        command: ["curl", "-sfL", "--skip-existing", "--remove-on-error", "--create-dirs", "-o", root.faviconFilePath, root.faviconUrl]
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                root.urlToLoad = `file://${root.faviconFilePath}`
        }
    }

    Component.onCompleted: {
        if (root.domainName !== "")
            faviconDownloadProcess.running = true
    }

    source: root.urlToLoad
    implicitSize: root.size

    layer.enabled: true
    layer.effect: OpacityMask {
        maskSource: Rectangle {
            width: root.implicitSize
            height: root.implicitSize
            radius: Appearance.rounding.full
        }
    }
}