import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property bool showCpu: pluginData.showCpu ?? true
    readonly property bool showTemp: pluginData.showTemp ?? true
    readonly property bool showMem: pluginData.showMem ?? true
    readonly property bool showNet: pluginData.showNet ?? true
    readonly property bool showDisk: pluginData.showDisk ?? false
    readonly property bool showGpu: pluginData.showGpu ?? false

    readonly property int chartWidth: pluginData.chartWidth ?? 44
    readonly property int historySeconds: pluginData.historyLength ?? 60
    readonly property int sampleIntervalMs: DgopService.updateInterval
    readonly property int maxPoints: Math.max(2, Math.round(historySeconds * 1000 / sampleIntervalMs))
    readonly property bool useCustomColors: pluginData.useCustomColors ?? false
    readonly property string gpuPciId: pluginData.gpuPciId ?? ""

    property var cpuHistory: []
    property var tempHistory: []
    property var memHistory: []
    property var netRxHistory: []
    property var netTxHistory: []
    property var diskReadHistory: []
    property var diskWriteHistory: []
    property var gpuTempHistory: []

    readonly property var selectedGpu: {
        const gpus = DgopService.availableGpus || [];
        for (let i = 0; i < gpus.length; i++) {
            if (gpus[i].pciId === gpuPciId)
                return gpus[i];
        }
        return gpus.length > 0 ? gpus[0] : null;
    }

    readonly property var metrics: {
        const defs = [];
        if (showCpu)
            defs.push({ key: "cpu", label: "CPU", icon: "memory", colorKeys: ["cpuColor"], themeColors: [Theme.primary], autoScale: false });
        if (showTemp)
            defs.push({ key: "temp", label: "Temp", icon: "device_thermostat", colorKeys: ["tempColor"], themeColors: [Theme.tertiary], autoScale: false });
        if (showMem)
            defs.push({ key: "mem", label: "RAM", icon: "developer_board", colorKeys: ["memColor"], themeColors: [Theme.secondary], autoScale: false });
        if (showNet)
            defs.push({ key: "net", label: "Network", icon: "network_check", colorKeys: ["netRxColor", "netTxColor"], themeColors: [Theme.warning, Theme.error], autoScale: true });
        if (showDisk)
            defs.push({ key: "disk", label: "Disk", icon: "storage", colorKeys: ["diskReadColor", "diskWriteColor"], themeColors: [Theme.info, Theme.success], autoScale: true });
        if (showGpu)
            defs.push({ key: "gpu", label: "GPU", icon: "auto_awesome_mosaic", colorKeys: ["gpuColor"], themeColors: [Theme.tertiary], autoScale: false });
        return defs.map(d => ({
            key: d.key,
            label: d.label,
            icon: d.icon,
            autoScale: d.autoScale,
            showIcon: pluginData[d.key + "ShowIcon"] ?? true,
            showValue: pluginData[d.key + "ShowValue"] ?? false,
            color: metricColor(d.colorKeys[0], d.themeColors[0]),
            color2: d.colorKeys.length > 1 ? metricColor(d.colorKeys[1], d.themeColors[1]) : "transparent"
        }));
    }

    function metricColor(settingKey, themeColor) {
        return useCustomColors ? (pluginData[settingKey] ?? themeColor) : themeColor;
    }

    popoutWidth: 380
    popoutHeight: 80 + metrics.length * 100

    readonly property var requiredModules: {
        const mods = [];
        if (showCpu || showTemp)
            mods.push("cpu");
        if (showMem)
            mods.push("memory");
        if (showNet)
            mods.push("network");
        if (showDisk)
            mods.push("disk");
        if (showGpu)
            mods.push("gpu");
        return mods;
    }

    readonly property string effectivePciId: showGpu && selectedGpu ? (selectedGpu.pciId || "") : ""

    property var _activeModules: []
    property string _activePciId: ""
    property bool _ready: false

    onRequiredModulesChanged: {
        if (!_ready)
            return;
        const previous = _activeModules;
        DgopService.addRef(requiredModules);
        DgopService.removeRef(previous);
        _activeModules = requiredModules;
    }

    onEffectivePciIdChanged: syncGpuRef()

    function syncGpuRef() {
        if (!_ready || _activePciId === effectivePciId)
            return;
        if (_activePciId)
            DgopService.removeGpuPciId(_activePciId);
        if (effectivePciId)
            DgopService.addGpuPciId(effectivePciId);
        _activePciId = effectivePciId;
    }

    Component.onCompleted: {
        DgopService.addRef(requiredModules);
        _activeModules = requiredModules;
        _ready = true;
        syncGpuRef();
    }

    Component.onDestruction: {
        DgopService.removeRef(_activeModules);
        if (_activePciId)
            DgopService.removeGpuPciId(_activePciId);
    }

    onMaxPointsChanged: {
        cpuHistory = cpuHistory.slice(-maxPoints);
        tempHistory = tempHistory.slice(-maxPoints);
        memHistory = memHistory.slice(-maxPoints);
        netRxHistory = netRxHistory.slice(-maxPoints);
        netTxHistory = netTxHistory.slice(-maxPoints);
        diskReadHistory = diskReadHistory.slice(-maxPoints);
        diskWriteHistory = diskWriteHistory.slice(-maxPoints);
        gpuTempHistory = gpuTempHistory.slice(-maxPoints);
    }

    function pushValue(arr, value) {
        var next = arr.slice();
        next.push(value);
        if (next.length > maxPoints)
            next.shift();
        return next;
    }

    function formatRate(bytesPerSec) {
        if (bytesPerSec < 1024)
            return bytesPerSec.toFixed(0) + " B/s";
        if (bytesPerSec < 1024 * 1024)
            return (bytesPerSec / 1024).toFixed(1) + " KB/s";
        return (bytesPerSec / (1024 * 1024)).toFixed(1) + " MB/s";
    }

    function historyFor(key) {
        switch (key) {
        case "cpu":
            return cpuHistory;
        case "temp":
            return tempHistory;
        case "mem":
            return memHistory;
        case "net":
            return netRxHistory;
        case "disk":
            return diskReadHistory;
        case "gpu":
            return gpuTempHistory;
        }
        return [];
    }

    function history2For(key) {
        if (key === "net")
            return netTxHistory;
        if (key === "disk")
            return diskWriteHistory;
        return [];
    }

    function pillValueText(key) {
        switch (key) {
        case "cpu":
            return DgopService.cpuUsage.toFixed(0) + "%";
        case "temp":
            return DgopService.cpuTemperature.toFixed(0) + "°";
        case "mem":
            return DgopService.memoryUsage.toFixed(0) + "%";
        case "net":
            return formatRate(DgopService.networkRxRate);
        case "disk":
            return formatRate(DgopService.diskReadRate);
        case "gpu":
            return (selectedGpu ? (selectedGpu.temperature || 0) : 0).toFixed(0) + "°";
        }
        return "";
    }

    function popoutValueText(key) {
        switch (key) {
        case "cpu":
            return DgopService.cpuUsage.toFixed(1) + "%";
        case "temp":
            return DgopService.cpuTemperature.toFixed(0) + "°C";
        case "mem":
            return DgopService.memoryUsage.toFixed(1) + "%  (" + (DgopService.usedMemoryMB / 1024).toFixed(1) + " / " + (DgopService.totalMemoryMB / 1024).toFixed(1) + " GB)";
        case "net":
            return "↓ " + formatRate(DgopService.networkRxRate) + "  ↑ " + formatRate(DgopService.networkTxRate);
        case "disk":
            return "R " + formatRate(DgopService.diskReadRate) + "  W " + formatRate(DgopService.diskWriteRate);
        case "gpu":
            return selectedGpu ? (selectedGpu.temperature || 0).toFixed(0) + "°C  (" + (selectedGpu.displayName || "GPU") + ")" : "no GPU detected";
        }
        return "";
    }

    function sampleMetrics() {
        if (showCpu)
            cpuHistory = pushValue(cpuHistory, DgopService.cpuUsage);
        if (showTemp)
            tempHistory = pushValue(tempHistory, DgopService.cpuTemperature);
        if (showMem)
            memHistory = pushValue(memHistory, DgopService.memoryUsage);
        if (showNet) {
            netRxHistory = pushValue(netRxHistory, DgopService.networkRxRate);
            netTxHistory = pushValue(netTxHistory, DgopService.networkTxRate);
        }
        if (showDisk) {
            diskReadHistory = pushValue(diskReadHistory, DgopService.diskReadRate);
            diskWriteHistory = pushValue(diskWriteHistory, DgopService.diskWriteRate);
        }
        if (showGpu)
            gpuTempHistory = pushValue(gpuTempHistory, selectedGpu ? (selectedGpu.temperature || 0) : 0);
    }

    Connections {
        target: DgopService

        function onIsUpdatingChanged() {
            if (!DgopService.isUpdating)
                root.sampleMetrics();
        }
    }

    component LineChart: Canvas {
        id: chart

        property var values: []
        property var values2: []
        property real fixedMax: 100
        property bool autoScale: false
        property color lineColor: Theme.primary
        property color lineColor2: "transparent"

        readonly property real effectiveMax: {
            if (!autoScale)
                return fixedMax;
            var max = 1024;
            for (var i = 0; i < values.length; i++)
                max = Math.max(max, values[i]);
            for (var j = 0; j < values2.length; j++)
                max = Math.max(max, values2[j]);
            return max * 1.1;
        }

        onValuesChanged: requestPaint()
        onValues2Changed: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        function drawSeries(ctx, vals, color) {
            if (vals.length < 2)
                return;
            var step = width / (root.maxPoints - 1);
            var offset = width - (vals.length - 1) * step;
            ctx.strokeStyle = color;
            ctx.lineWidth = 1.5;
            ctx.beginPath();
            for (var i = 0; i < vals.length; i++) {
                var x = offset + i * step;
                var y = height - Math.min(1, vals[i] / effectiveMax) * (height - 2) - 1;
                if (i === 0)
                    ctx.moveTo(x, y);
                else
                    ctx.lineTo(x, y);
            }
            ctx.stroke();
            ctx.lineTo(width, height);
            ctx.lineTo(offset, height);
            ctx.closePath();
            ctx.fillStyle = Qt.rgba(color.r, color.g, color.b, 0.18);
            ctx.fill();
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            drawSeries(ctx, values, lineColor);
            if (values2.length > 0)
                drawSeries(ctx, values2, lineColor2);
        }
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS

            Repeater {
                model: root.metrics

                Row {
                    id: hMetric

                    required property var modelData

                    spacing: Theme.spacingXS
                    anchors.verticalCenter: parent.verticalCenter

                    DankIcon {
                        visible: hMetric.modelData.showIcon
                        name: hMetric.modelData.icon
                        size: root.iconSize - 4
                        color: hMetric.modelData.color
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    StyledText {
                        visible: hMetric.modelData.showValue
                        text: root.pillValueText(hMetric.modelData.key)
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceText
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    LineChart {
                        width: root.chartWidth
                        height: root.widgetThickness - 10
                        anchors.verticalCenter: parent.verticalCenter
                        values: root.historyFor(hMetric.modelData.key)
                        values2: root.history2For(hMetric.modelData.key)
                        autoScale: hMetric.modelData.autoScale
                        lineColor: hMetric.modelData.color
                        lineColor2: hMetric.modelData.color2
                    }
                }
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            Repeater {
                model: root.metrics

                Column {
                    id: vMetric

                    required property var modelData

                    spacing: Theme.spacingXS
                    anchors.horizontalCenter: parent.horizontalCenter

                    DankIcon {
                        visible: vMetric.modelData.showIcon
                        name: vMetric.modelData.icon
                        size: root.iconSize - 6
                        color: vMetric.modelData.color
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    StyledText {
                        visible: vMetric.modelData.showValue
                        text: root.pillValueText(vMetric.modelData.key)
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceText
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    LineChart {
                        width: root.widgetThickness - 10
                        height: 24
                        anchors.horizontalCenter: parent.horizontalCenter
                        values: root.historyFor(vMetric.modelData.key)
                        values2: root.history2For(vMetric.modelData.key)
                        autoScale: vMetric.modelData.autoScale
                        lineColor: vMetric.modelData.color
                        lineColor2: vMetric.modelData.color2
                    }
                }
            }
        }
    }

    popoutContent: Component {
        Column {
            spacing: Theme.spacingM
            padding: Theme.spacingL

            StyledText {
                text: "System Monitor"
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Font.Medium
                color: Theme.surfaceText
            }

            Repeater {
                model: root.metrics

                Column {
                    id: section

                    required property var modelData

                    spacing: Theme.spacingXS

                    Row {
                        spacing: Theme.spacingS

                        DankIcon {
                            name: section.modelData.icon
                            size: Theme.iconSize - 6
                            color: section.modelData.color
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        StyledText {
                            text: section.modelData.label
                            font.pixelSize: Theme.fontSizeSmall
                            color: section.modelData.color
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        StyledText {
                            text: root.popoutValueText(section.modelData.key)
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.surfaceText
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    LineChart {
                        width: root.popoutWidth - Theme.spacingL * 2
                        height: 64
                        values: root.historyFor(section.modelData.key)
                        values2: root.history2For(section.modelData.key)
                        autoScale: section.modelData.autoScale
                        lineColor: section.modelData.color
                        lineColor2: section.modelData.color2
                    }
                }
            }
        }
    }
}
