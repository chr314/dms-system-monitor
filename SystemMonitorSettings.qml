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

    StyledText {
        width: parent.width
        text: "General"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.primary
    }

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
        settingKey: "useCustomColors"
        label: "Custom colors"
        description: "Use the per-metric colors below instead of theme colors"
        defaultValue: false
    }

    StyledText {
        width: parent.width
        text: "CPU"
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

    ColorSetting {
        settingKey: "cpuColor"
        label: "Color"
        defaultValue: Theme.primary
    }

    StyledText {
        width: parent.width
        text: "CPU temperature"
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

    ColorSetting {
        settingKey: "tempColor"
        label: "Color"
        defaultValue: Theme.tertiary
    }

    StyledText {
        width: parent.width
        text: "Memory"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.primary
    }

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

    ColorSetting {
        settingKey: "memColor"
        label: "Color"
        defaultValue: Theme.secondary
    }

    StyledText {
        width: parent.width
        text: "Network"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.primary
    }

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

    StyledText {
        width: parent.width
        text: "Disk I/O"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.primary
    }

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

    StyledText {
        width: parent.width
        text: "GPU"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.primary
    }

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

    ColorSetting {
        settingKey: "gpuColor"
        label: "Color"
        defaultValue: Theme.tertiary
    }
}
