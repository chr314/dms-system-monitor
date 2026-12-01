import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import qs.DCommon.Widgets

PluginComponent {
    id: root

    readonly property bool showCpu: pluginData.showCpu ?? true
    readonly property bool showCpuFreq: pluginData.showCpuFreq ?? false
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
    readonly property bool smoothCharts: pluginData.smoothCharts ?? true
    readonly property string gpuPciId: pluginData.gpuPciId ?? ""

    property var histories: ({})
    property int cpuFreqMaxMHz: 0

    FileView {
        id: cpuFreqMaxFile

        path: "/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq"
        blockLoading: true
        watchChanges: false
        onLoaded: {
            const kHz = parseInt(cpuFreqMaxFile.text().trim(), 10);
            root.cpuFreqMaxMHz = isNaN(kHz) ? 0 : Math.round(kHz / 1000);
        }
        onLoadFailed: error => root.cpuFreqMaxMHz = 0
    }

    readonly property var selectedGpu: {
        const gpus = DgopService.availableGpus || [];
        for (let i = 0; i < gpus.length; i++) {
            if (gpus[i].pciId === gpuPciId)
                return gpus[i];
        }
        return gpus.length > 0 ? gpus[0] : null;
    }

    readonly property var metricDefs: [
        {
            key: "cpu",
            show: showCpu,
            module: "cpu",
            label: "CPU",
            icon: "memory",
            series: ["cpu"],
            colors: [["cpuColor", "primary"]],
            autoScale: false
        },
        {
            key: "cpuFreq",
            show: showCpuFreq,
            module: "cpu",
            label: "Freq",
            icon: "speed",
            series: ["cpuFreq"],
            colors: [["cpuFreqColor", "info"]],
            autoScale: cpuFreqMaxMHz <= 0,
            fixedMax: cpuFreqMaxMHz
        },
        {
            key: "temp",
            show: showTemp,
            module: "cpu",
            label: "Temp",
            icon: "device_thermostat",
            series: ["temp"],
            colors: [["tempColor", "tertiary"]],
            autoScale: false
        },
        {
            key: "mem",
            show: showMem,
            module: "memory",
            label: "RAM",
            icon: "developer_board",
            series: ["mem"],
            colors: [["memColor", "secondary"]],
            autoScale: false
        },
        {
            key: "net",
            show: showNet,
            module: "network",
            label: "Network",
            icon: "network_check",
            series: ["netRx", "netTx"],
            colors: [["netRxColor", "warning"], ["netTxColor", "error"]],
            autoScale: true
        },
        {
            key: "disk",
            show: showDisk,
            module: "disk",
            label: "Disk",
            icon: "storage",
            series: ["diskRead", "diskWrite"],
            colors: [["diskReadColor", "info"], ["diskWriteColor", "success"]],
            autoScale: true
        },
        {
            key: "gpu",
            show: showGpu,
            module: "gpu",
            label: "GPU",
            icon: "auto_awesome_mosaic",
            series: ["gpuTemp"],
            colors: [["gpuColor", "tertiary"]],
            autoScale: false
        }
    ]

    readonly property var orderedDefs: {
        const order = pluginData.metricOrder ?? [];
        const ranked = [];
        for (const k of order) {
            const d = metricDefs.find(m => m.key === k);
            if (d && !ranked.includes(d))
                ranked.push(d);
        }
        for (const d of metricDefs) {
            if (!ranked.includes(d))
                ranked.push(d);
        }
        return ranked;
    }

    readonly property var metrics: orderedDefs.filter(d => d.show).map(d => ({
        key: d.key,
        label: d.label,
        icon: d.icon,
        series: d.series,
        autoScale: d.autoScale,
        fixedMax: d.fixedMax ?? 100,
        showIcon: pluginData[d.key + "ShowIcon"] ?? true,
        showValue: pluginData[d.key + "ShowValue"] ?? false,
        showChart: pluginData[d.key + "ShowChart"] ?? true,
        color: metricColor(d.colors[0]),
        color2: d.colors.length > 1 ? metricColor(d.colors[1]) : "transparent"
    }))

    function metricColor(pair) {
        return useCustomColors ? (pluginData[pair[0]] ?? Theme[pair[1]]) : Theme[pair[1]];
    }

    popoutWidth: 380
    popoutHeight: 80 + metrics.length * 100

    readonly property var requiredModules: {
        const mods = [];
        for (const d of metricDefs) {
            if (d.show && !mods.includes(d.module))
                mods.push(d.module);
        }
        return mods;
    }

    readonly property string effectivePciId: showGpu && selectedGpu ? (selectedGpu.pciId || "") : ""

    property var _activeModules: []
    property string _activePciId: ""
    property bool _ready: false

    onRequiredModulesChanged: {
        if (!_ready || JSON.stringify(requiredModules) === JSON.stringify(_activeModules))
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
        const next = {};
        for (const key of Object.keys(histories))
            next[key] = histories[key].slice(-maxPoints);
        histories = next;
    }

    function pushValue(arr, value) {
        const next = arr.slice();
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

    function sampleValue(series) {
        switch (series) {
            case "cpu":
                return DgopService.cpuUsage;
            case "cpuFreq":
                return DgopService.cpuFrequency;
            case "temp":
                return DgopService.cpuTemperature;
            case "mem":
                return DgopService.memoryUsage;
            case "netRx":
                return DgopService.networkRxRate;
            case "netTx":
                return DgopService.networkTxRate;
            case "diskRead":
                return DgopService.diskReadRate;
            case "diskWrite":
                return DgopService.diskWriteRate;
            case "gpuTemp":
                return selectedGpu ? (selectedGpu.temperature || 0) : 0;
        }
        return 0;
    }

    function pillValueText(key) {
        switch (key) {
            case "cpu":
                return DgopService.cpuUsage.toFixed(0) + "%";
            case "cpuFreq":
                return (DgopService.cpuFrequency / 1000).toFixed(1) + " GHz";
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
            case "cpuFreq":
                return DgopService.cpuFrequency.toFixed(0) + " MHz" + (cpuFreqMaxMHz > 0 ? "  (max " + cpuFreqMaxMHz + " MHz)" : "");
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
        const next = Object.assign({}, histories);
        for (const m of metrics) {
            for (const s of m.series)
                next[s] = pushValue(next[s] ?? [], sampleValue(s));
        }
        histories = next;
    }

    Connections {
        target: DgopService

        function onIsUpdatingChanged() {
            if (!DgopService.isUpdating)
                root.sampleMetrics();
        }
    }

    component LineChart: Canvas {
        renderStrategy: Canvas.Cooperative

        property var values: []
        property var values2: []
        property real fixedMax: 100
        property bool autoScale: false
        property color lineColor: Theme.primary
        property color lineColor2: "transparent"

        readonly property real effectiveMax: {
            if (!autoScale)
                return fixedMax;
            let max = 1024;
            for (const v of values)
                max = Math.max(max, v);
            for (const v of values2)
                max = Math.max(max, v);
            return max * 1.1;
        }

        readonly property bool smoothLines: root.smoothCharts

        onValuesChanged: requestPaint()
        onValues2Changed: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onSmoothLinesChanged: requestPaint()

        function drawSeries(ctx, vals, color) {
            if (vals.length < 2)
                return;
            const step = width / (root.maxPoints - 1);
            const offset = width - (vals.length - 1) * step;
            const xs = [];
            const ys = [];
            for (let i = 0; i < vals.length; i++) {
                xs.push(offset + i * step);
                ys.push(height - Math.min(1, vals[i] / effectiveMax) * (height - 2) - 1);
            }
            ctx.strokeStyle = color;
            ctx.lineWidth = 1.5;
            ctx.beginPath();
            ctx.moveTo(xs[0], ys[0]);
            if (smoothLines) {
                for (let i = 1; i < xs.length - 1; i++)
                    ctx.quadraticCurveTo(xs[i], ys[i], (xs[i] + xs[i + 1]) / 2, (ys[i] + ys[i + 1]) / 2);
                ctx.lineTo(xs[xs.length - 1], ys[ys.length - 1]);
            } else {
                for (let i = 1; i < xs.length; i++)
                    ctx.lineTo(xs[i], ys[i]);
            }
            ctx.stroke();
            ctx.lineTo(width, height);
            ctx.lineTo(offset, height);
            ctx.closePath();
            ctx.fillStyle = Qt.rgba(color.r, color.g, color.b, 0.18);
            ctx.fill();
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            drawSeries(ctx, values, lineColor);
            if (values2.length > 0)
                drawSeries(ctx, values2, lineColor2);
        }
    }

    component MetricPill: Grid {
        id: pill

        property var metric
        property bool vertical: false
        property int pillIconSize
        property int chartW
        property int chartH

        columns: vertical ? 1 : 3
        spacing: Theme.spacingXS
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter

        DIcon {
            visible: pill.metric.showIcon
            name: pill.metric.icon
            size: pill.pillIconSize
            color: pill.metric.color
        }

        StyledText {
            visible: pill.metric.showValue
            text: root.pillValueText(pill.metric.key)
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceText
        }

        LineChart {
            visible: pill.metric.showChart
            width: pill.chartW
            height: pill.chartH
            values: root.histories[pill.metric.series[0]] ?? []
            values2: pill.metric.series.length > 1 ? (root.histories[pill.metric.series[1]] ?? []) : []
            autoScale: pill.metric.autoScale
            fixedMax: pill.metric.fixedMax
            lineColor: pill.metric.color
            lineColor2: pill.metric.color2
        }
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS

            Repeater {
                model: root.metrics

                MetricPill {
                    required property var modelData

                    metric: modelData
                    pillIconSize: root.iconSize - 4
                    chartW: root.chartWidth
                    chartH: root.widgetThickness - 10
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            Repeater {
                model: root.metrics

                MetricPill {
                    required property var modelData

                    vertical: true
                    metric: modelData
                    pillIconSize: root.iconSize - 6
                    chartW: root.widgetThickness - 10
                    chartH: 24
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            headerText: "System Monitor"
            showCloseButton: true

            headerActions: Component {
                Row {
                    spacing: Theme.spacingXS

                    DActionButton {
                        iconName: "settings"
                        tooltipText: "Plugin settings"
                        onClicked: {
                            root.closePopout();
                            PopoutService.openSettingsWithTab("plugins");
                        }
                    }

                    DActionButton {
                        iconName: "open_in_new"
                        tooltipText: "Open system monitor"
                        onClicked: {
                            root.closePopout();
                            PopoutService.showProcessListModal();
                        }
                    }
                }
            }

            Column {
                id: metricsColumn

                width: parent.width
                spacing: Theme.spacingM
                leftPadding: Theme.spacingS
                rightPadding: Theme.spacingS
                bottomPadding: Theme.spacingS

                Repeater {
                    model: root.metrics

                    Column {
                        id: section

                        required property var modelData

                        spacing: Theme.spacingXS

                        Row {
                            spacing: Theme.spacingS

                            DIcon {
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
                            width: metricsColumn.width - Theme.spacingS * 2
                            height: 64
                            values: root.histories[section.modelData.series[0]] ?? []
                            values2: section.modelData.series.length > 1 ? (root.histories[section.modelData.series[1]] ?? []) : []
                            autoScale: section.modelData.autoScale
                            fixedMax: section.modelData.fixedMax
                            lineColor: section.modelData.color
                            lineColor2: section.modelData.color2
                        }
                    }
                }
            }
        }
    }
}
