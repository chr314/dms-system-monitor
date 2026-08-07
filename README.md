# System Monitor

Real-time system monitor plugin for [DankMaterialShell](https://danklinux.com/) — compact line charts for CPU,
frequency, temperature, RAM, network, disk and GPU right in the DankBar, with a detailed popout on click.

![popup screenshot](screenshots/popup.png)

## Features

- Live line charts in the bar (horizontal and vertical bars supported)
- Click popout with larger charts and exact current values
- Metrics: CPU usage, CPU frequency, CPU temperature, RAM usage, network up/down, disk read/write, GPU temperature
- Per-metric options: enable/disable, show icon, show live value, custom color
- Reorderable metrics — pick the order they appear in the bar and the popout
- Configurable chart width and history length (30–300 s)
- Theme colors by default, fully customizable per-series colors

## Requirements

- DankMaterialShell ≥ 1.5.0
- [`dgop`](https://github.com/AvengeMedia/dgop) (DMS's system stats backend — installed with DMS)

## [Installation](dms://plugin/install/systemMonitor)

```sh
dms plugins install systemMonitor
```

OR

```sh
git clone https://github.com/chr314/dms-system-monitor \
    ~/.config/DankMaterialShell/plugins/system-monitor
```

Then open **Settings → Plugins**, hit **Scan**, and enable **System Monitor**. Add the widget to a bar section via
**Settings → Dank Bar → Widgets**.

## Settings

Open the plugin's settings from **Settings → Plugins → System Monitor**.

### General

| Setting        | Key               | Default | Description                                       |
|----------------|-------------------|---------|---------------------------------------------------|
| Chart width    | `chartWidth`      | 44 px   | Width of each chart in the bar                    |
| History length | `historyLength`   | 60 s    | Chart time window                                 |
| Custom colors  | `useCustomColors` | off     | Use the per-metric colors instead of theme colors |

### Per metric

Every metric has its own section with the same set of options (`<metric>` = `cpu`, `cpuFreq`, `temp`, `mem`, `net`,
`disk`, `gpu`):

| Setting     | Key                                                                                                                            | Default                                    | Description                                    |
|-------------|--------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------|------------------------------------------------|
| Show metric | `showCpu` / `showCpuFreq` / `showTemp` / `showMem` / `showNet` / `showDisk` / `showGpu`                                        | CPU/temp/RAM/network on; freq/disk/GPU off | Show this metric's chart in the bar and popout |
| Show icon   | `<metric>ShowIcon`                                                                                                             | on                                         | Metric icon next to the chart                  |
| Show value  | `<metric>ShowValue`                                                                                                            | off                                        | Live value between the icon and the chart      |
| Color       | `cpuColor`, `cpuFreqColor`, `tempColor`, `memColor`, `netRxColor`, `netTxColor`, `diskReadColor`, `diskWriteColor`, `gpuColor` | theme colors                               | Applied when custom colors is on               |
| GPU         | `gpuPciId`                                                                                                                     | first GPU                                  | Which GPU to monitor (GPU section only)        |

## Development

Symlink the repo into the plugins directory and reload:

```sh
ln -s "$(pwd)" ~/.config/DankMaterialShell/plugins/system-monitor
dms ipc call plugins reload systemMonitor
```

## License

[MIT](LICENSE)
