# On This Day — KDE Plasma Widget

A Plasma 6 desktop widget that displays historical events, births, and deaths that occurred on today's date, powered by the [Wikimedia On This Day API](https://api.wikimedia.org/wiki/Feed_API/Reference/On_this_day).

## Features

- Shows **Highlights**, **Events**, **Births**, and **Deaths** in tabbed sections
- Data is fetched automatically on startup and refreshed once per day
- Manual refresh button in the widget header
- Configurable tabs — show only the categories you care about
- Events sorted by year (most recent first)

## Requirements

- KDE Plasma 6
- Internet connection (for Wikimedia API)

## Installation

### Using the install script

```bash
git clone https://github.com/sp1k36772/on-this-day-widget.git
cd on-this-day-widget
bash install.sh
```

The script copies the widget to `~/.local/share/plasma/plasmoids/` and restarts the Plasma shell.

After installation, right-click your desktop → **Add Widgets** → search for **"On This Day"**.

### Manual installation

```bash
mkdir -p ~/.local/share/plasma/plasmoids/com.local.onthisday
cp metadata.json ~/.local/share/plasma/plasmoids/com.local.onthisday/
cp -r contents  ~/.local/share/plasma/plasmoids/com.local.onthisday/
plasmashell --replace &
```

## Configuration

Right-click the widget → **Configure** to choose which tabs are visible:

| Tab | Description |
|-----|-------------|
| ★ Highlights | Editor-curated picks (~5–10 per day) |
| Events | All historical events |
| Births | Notable births |
| Deaths | Notable deaths |

If all tabs are unchecked, Highlights is shown as a fallback.

## License

MIT — see [LICENSE](LICENSE) for details.

## Author

Matthew Nicolella — sp1k3677@gmail.com
