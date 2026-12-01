import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import qs.DCommon.Widgets

PluginSettings {
    id: root

    pluginId: "systemMonitor"

    Component.onCompleted: DgopService.addRef(["gpu"])
    Component.onDestruction: DgopService.removeRef(["gpu"])

    StyledText {
        width: parent.width
        text: "System Monitor Settings"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    DTabBar {
        id: tabBar

        width: parent.width
        tabHeight: 48
        model: [
            {text: "General", icon: "tune"},
            {text: "CPU", icon: "memory"},
            {text: "RAM", icon: "developer_board"},
            {text: "Net", icon: "network_check"},
            {text: "Disk", icon: "storage"},
            {text: "GPU", icon: "auto_awesome_mosaic"},
            {text: "Order", icon: "reorder"}
        ]
        onTabClicked: index => currentIndex = index
    }

    Column {
        width: parent.width
        visible: tabBar.currentIndex === 0
        spacing: Theme.spacingM

        SliderSetting {
            settingKey: "chartWidth"
            label: "Chart width"
            description: "Width of each chart in the bar"
            defaultValue: 44
            minimum: 24
            maximum: 100
            unit: "px"
            leftIcon: "width"
        }

        SliderSetting {
            settingKey: "historyLength"
            label: "History length"
            description: "Seconds of history kept (one sample per stats refresh, ~3 s)"
            defaultValue: 60
            minimum: 30
            maximum: 300
            unit: "s"
            leftIcon: "history"
        }

        ToggleSetting {
            settingKey: "smoothCharts"
            label: "Smooth lines"
            description: "Draw charts with curved lines instead of straight segments"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "useCustomColors"
            label: "Custom colors"
            description: "Use the per-metric colors in each tab instead of theme colors"
            defaultValue: false
        }
    }

    Column {
        width: parent.width
        visible: tabBar.currentIndex === 1
        spacing: Theme.spacingM

        StyledText {
            width: parent.width
            text: "Usage"
            font.pixelSize: Theme.fontSizeMedium
            font.weight: Font.Medium
            color: Theme.primary
        }

        ToggleSetting {
            settingKey: "showCpu"
            label: "Show CPU usage"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "cpuShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "cpuShowValue"
            label: "Show value"
            description: "Live value between the icon and the chart"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "cpuShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "cpuColor"
            label: "Color"
            defaultValue: Theme.primary
        }

        StyledText {
            width: parent.width
            text: "Temperature"
            font.pixelSize: Theme.fontSizeMedium
            font.weight: Font.Medium
            color: Theme.primary
        }

        ToggleSetting {
            settingKey: "showTemp"
            label: "Show CPU temperature"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "tempShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "tempShowValue"
            label: "Show value"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "tempShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "tempColor"
            label: "Color"
            defaultValue: Theme.tertiary
        }

        StyledText {
            width: parent.width
            text: "Frequency"
            font.pixelSize: Theme.fontSizeMedium
            font.weight: Font.Medium
            color: Theme.primary
        }

        ToggleSetting {
            settingKey: "showCpuFreq"
            label: "Show CPU frequency"
            description: "Charted against the CPU's maximum clock"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "cpuFreqShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "cpuFreqShowValue"
            label: "Show value"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "cpuFreqShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "cpuFreqColor"
            label: "Color"
            defaultValue: Theme.info
        }
    }

    Column {
        width: parent.width
        visible: tabBar.currentIndex === 2
        spacing: Theme.spacingM

        ToggleSetting {
            settingKey: "showMem"
            label: "Show memory usage"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "memShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "memShowValue"
            label: "Show value"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "memShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "memColor"
            label: "Color"
            defaultValue: Theme.secondary
        }
    }

    Column {
        width: parent.width
        visible: tabBar.currentIndex === 3
        spacing: Theme.spacingM

        ToggleSetting {
            settingKey: "showNet"
            label: "Show network"
            description: "Download and upload rates"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "netShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "netShowValue"
            label: "Show value"
            description: "Shows the download rate in the bar"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "netShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "netRxColor"
            label: "Download color"
            defaultValue: Theme.warning
        }

        ColorSetting {
            settingKey: "netTxColor"
            label: "Upload color"
            defaultValue: Theme.error
        }
    }

    Column {
        width: parent.width
        visible: tabBar.currentIndex === 4
        spacing: Theme.spacingM

        ToggleSetting {
            settingKey: "showDisk"
            label: "Show disk I/O"
            description: "Read and write rates"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "diskShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "diskShowValue"
            label: "Show value"
            description: "Shows the read rate in the bar"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "diskShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "diskReadColor"
            label: "Read color"
            defaultValue: Theme.info
        }

        ColorSetting {
            settingKey: "diskWriteColor"
            label: "Write color"
            defaultValue: Theme.success
        }
    }

    Column {
        width: parent.width
        visible: tabBar.currentIndex === 5
        spacing: Theme.spacingM

        ToggleSetting {
            settingKey: "showGpu"
            label: "Show GPU temperature"
            defaultValue: false
        }

        SelectionSetting {
            settingKey: "gpuPciId"
            label: "GPU"
            description: "GPU to monitor when the GPU chart is enabled"
            options: (DgopService.availableGpus || []).map(g => ({
                label: g.displayName || g.pciId,
                value: g.pciId
            }))
            defaultValue: ""
        }

        ToggleSetting {
            settingKey: "gpuShowIcon"
            label: "Show icon"
            defaultValue: true
        }

        ToggleSetting {
            settingKey: "gpuShowValue"
            label: "Show value"
            defaultValue: false
        }

        ToggleSetting {
            settingKey: "gpuShowChart"
            label: "Show chart"
            description: "Chart in the bar"
            defaultValue: true
        }

        ColorSetting {
            settingKey: "gpuColor"
            label: "Color"
            defaultValue: Theme.tertiary
        }
    }

    Column {
        id: orderTab

        readonly property var metricMeta: [
            {key: "cpu", label: "CPU", icon: "memory", showKey: "showCpu", defaultShow: true},
            {key: "cpuFreq", label: "Freq", icon: "speed", showKey: "showCpuFreq", defaultShow: false},
            {key: "temp", label: "Temp", icon: "device_thermostat", showKey: "showTemp", defaultShow: true},
            {key: "mem", label: "RAM", icon: "developer_board", showKey: "showMem", defaultShow: true},
            {key: "net", label: "Network", icon: "network_check", showKey: "showNet", defaultShow: true},
            {key: "disk", label: "Disk", icon: "storage", showKey: "showDisk", defaultShow: false},
            {key: "gpu", label: "GPU", icon: "auto_awesome_mosaic", showKey: "showGpu", defaultShow: false}
        ]

        property var order: []
        property var shown: ({})

        function metaFor(key) {
            return metricMeta.find(m => m.key === key);
        }

        function loadValue() {
            const keys = metricMeta.map(m => m.key);
            const stored = root.loadValue("metricOrder", []);
            const next = (Array.isArray(stored) ? stored : []).filter(k => keys.includes(k));
            for (const k of keys) {
                if (!next.includes(k))
                    next.push(k);
            }
            order = next;

            const flags = {};
            for (const m of metricMeta)
                flags[m.key] = root.loadValue(m.showKey, m.defaultShow);
            shown = flags;
        }

        function move(index, delta) {
            const next = order.slice();
            const key = next.splice(index, 1)[0];
            next.splice(index + delta, 0, key);
            order = next;
            root.saveValue("metricOrder", next);
        }

        Component.onCompleted: Qt.callLater(loadValue)

        width: parent.width
        visible: tabBar.currentIndex === 6
        spacing: Theme.spacingS

        StyledText {
            width: parent.width
            text: "Order metrics as they appear in the bar and the popout"
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
            wrapMode: Text.WordWrap
        }

        Repeater {
            model: orderTab.order

            Rectangle {
                id: orderRow

                required property int index
                required property string modelData

                readonly property var meta: orderTab.metaFor(modelData)
                readonly property bool isShown: orderTab.shown[modelData] ?? false

                width: orderTab.width
                height: 48
                radius: Theme.cornerRadius
                color: Theme.surfaceContainer

                DIcon {
                    id: metricIcon

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.spacingM
                    anchors.verticalCenter: parent.verticalCenter
                    name: orderRow.meta.icon
                    size: Theme.iconSize
                    color: orderRow.isShown ? Theme.primary : Theme.outline
                }

                StyledText {
                    id: metricLabel

                    anchors.left: metricIcon.right
                    anchors.leftMargin: Theme.spacingM
                    anchors.verticalCenter: parent.verticalCenter
                    text: orderRow.meta.label
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.Medium
                    color: orderRow.isShown ? Theme.surfaceText : Theme.outline
                }

                DIcon {
                    anchors.left: metricLabel.right
                    anchors.leftMargin: Theme.spacingS
                    anchors.verticalCenter: parent.verticalCenter
                    name: "visibility_off"
                    size: 14
                    color: Theme.outline
                    visible: !orderRow.isShown
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.spacingS
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.spacingXS

                    DActionButton {
                        buttonSize: 32
                        iconName: "keyboard_arrow_up"
                        iconSize: 18
                        enabled: orderRow.index > 0
                        iconColor: enabled ? Theme.surfaceText : Theme.outlineVariant
                        onClicked: orderTab.move(orderRow.index, -1)
                    }

                    DActionButton {
                        buttonSize: 32
                        iconName: "keyboard_arrow_down"
                        iconSize: 18
                        enabled: orderRow.index < orderTab.order.length - 1
                        iconColor: enabled ? Theme.surfaceText : Theme.outlineVariant
                        onClicked: orderTab.move(orderRow.index, 1)
                    }
                }
            }
        }
    }
}
