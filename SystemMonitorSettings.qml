import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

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

    DankTabBar {
        id: tabBar

        width: parent.width
        tabHeight: 48
        model: [
            {text: "General", icon: "tune"},
            {text: "CPU", icon: "memory"},
            {text: "RAM", icon: "developer_board"},
            {text: "Net", icon: "network_check"},
            {text: "Disk", icon: "storage"},
            {text: "GPU", icon: "auto_awesome_mosaic"}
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
}
