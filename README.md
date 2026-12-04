# Statistics Combinators Updated

[![Mod Portal version](https://img.shields.io/factorio-mod-portal/v/statistics-combinator-updated)](https://mods.factorio.com/mod/statistics-combinator-updated)
[![Factorio version](https://img.shields.io/factorio-mod-portal/factorio-version/statistics-combinator-updated)](https://mods.factorio.com/mod/statistics-combinator-updated)
[![Downloads](https://img.shields.io/factorio-mod-portal/dt/statistics-combinator-updated)](https://mods.factorio.com/mod/statistics-combinator-updated)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A Factorio 2.x mod that turns the production and consumption numbers from the **P** (Production statistics) screen into circuit network signals.

This is a full rewrite of [Statistics Combinators](https://mods.factorio.com/mod/statistics-combinator) by **bosje**, updated for Factorio 2.0 with a redesigned GUI and support for items, fluids and quality.

## Features

### Statistics Combinator

Reads the production statistics for any items or fluids you choose and outputs them as signals.

* **Production / Consumption toggle:** one combinator handles both modes, switched with a single toggle.
* **Pick your signals:** add item and fluid signals through an interface that works like the vanilla Constant Combinator.
* **Choose an interval:** each signal outputs the amount produced or consumed over the selected time window.
* **Quality aware:** works with items and fluids of any quality.
* Values refresh every second.

### Pollution Combinator

Outputs the total pollution **created** on its surface during the selected interval.

* Outputs on the **P** signal by default.
* Place it on the surface you want to monitor (Nauvis, Vulcanus, a space platform and so on).
* It reports pollution produced in the interval, not the amount currently sitting in the pollution cloud.

### Time intervals

Both combinators support the same intervals as the in-game statistics screen:

| | | | |
|---|---|---|---|
| 5 seconds | 1 minute | 10 minutes | 1 hour |
| 10 hours | 50 hours | 250 hours | 1000 hours |

### Settings that stick

The selected mode, interval and signals are kept through:

* saving and loading
* mod updates
* cloning
* copy and paste
* blueprints

## Compatibility

* **Factorio:** 2.0 to 2.1
* **Space Age:** supported
* **Pyanodons:** optional support. With PyCoal Processing installed, the technology and recipes unlock at Py Science Pack 1 instead of later in the tech tree.

### Upgrading from older versions

Existing Production Combinators and Consumption Combinators from earlier versions are migrated automatically to the new Statistics Combinator. Their signals, interval and mode are preserved, so nothing in an existing save needs rebuilding.

## Installation

**In game (recommended)**

1. Open **Mods** from the main menu.
2. Search for **Statistics Combinators Updated** and click **Install**.

**From the Mod Portal**

Download the latest release from the [Mod Portal page](https://mods.factorio.com/mod/statistics-combinator-updated) and drop the `.zip` into your mods folder:

| OS | Mods folder |
|---|---|
| Windows | `%appdata%\Factorio\mods` |
| macOS | `~/Library/Application Support/factorio/mods` |
| Linux | `~/.factorio/mods` |

**From source**

Clone this repository into your mods folder. The folder name must match the mod name and version in `info.json` (for example `statistics-combinator-updated_0.3.0`), or be zipped with that name.

## Usage

1. Research the unlocking technology and craft a **Statistics Combinator** or **Pollution Combinator**.
2. Place it and open its GUI.
3. **Statistics Combinator:** choose Production or Consumption, pick a time interval, then add the item and fluid signals you want to track.
4. **Pollution Combinator:** pick a time interval. The output appears on signal P.
5. Connect a red or green wire and use the values like any other circuit signal, for example to throttle a factory block when consumption outpaces production.

## Changelog

### 0.3.0

**Major features**

* Production and Consumption Combinators merged into a single Statistics Combinator with a mode switch.
* New Pollution Combinator that outputs total pollution created on its current surface.

**Changes**

* Legacy combinators migrate automatically, keeping their signals, interval and mode.
* Interval and mode now persist through save updates, cloning, copy and paste, and blueprints.
* Removed the legacy settings panels. The custom panel no longer appears on vanilla Constant Combinators.
* Optional Pyanodons compatibility: with PyCoal Processing installed, the technology and recipes unlock at Py1 science.

See [`changelog.txt`](changelog.txt) for the full history.

## Credits

* Original mod: [Statistics Combinators](https://mods.factorio.com/mod/statistics-combinator) by **bosje**
* Rewrite and maintenance: **ShaneS15_**

## Feedback

Bug reports and suggestions are welcome, either as a GitHub issue or on the [Mod Portal discussion page](https://mods.factorio.com/mod/statistics-combinator-updated/discussion).

## License

Released under the [MIT License](LICENSE).
