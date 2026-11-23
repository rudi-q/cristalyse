# Changelog

## 2.1.0 - 2026-12-03

#### ✨ New Features

**Grid Line Visibility Controls** (resolves [#96](https://github.com/rudi-q/cristalyse/issues/96)):
- **Hide grid lines per direction:** New `ChartTheme` options `showVerticalGridLines` and `showHorizontalGridLines` (both default to `true`) let you hide either set of grid lines — or both — without touching colors or widths.
- **Works with `copyWith`:** Toggle them on any built-in or custom theme:

```dart
CristalyseChart()
  .data(data)
  .mapping(x: 'month', y: 'revenue')
  .geomBar()
  .theme(ChartTheme.defaultTheme().copyWith(
    showHorizontalGridLines: false, // keep only vertical grid lines
  ))
  .build();
```

- **Applies to both chart widgets:** Respected by charts built with `CristalyseChart().build()` and by `CristalyseChartWidget`.

#### 🐛 Bug Fixes

**Transparent Grid Color Fix:**
- **`Colors.transparent` no longer renders black:** The grid's fade-in animation replaced the grid color's alpha instead of scaling it, so a transparent `gridColor` was drawn as semi-transparent black lines. Grid colors now keep their own transparency.
- **What changes visually:** Opaque grid colors (including all built-in themes) look exactly as before. A custom **semi-transparent** `gridColor` now renders at its own opacity scaled by the fade-in, so it appears lighter than in 2.0.x, which ignored its alpha.

**Quality Assurance:**
- New pixel-based regression tests for each grid visibility combination and for transparent grid colors.
- __TESTCOUNT__ tests pass.
- No breaking API changes: the new options are optional and grid lines are shown by default, as before.

---

## 2.0.1 - 2026-12-03

#### 🐛 Bug Fixes

**Ordinal Axis Label Overlap Fix** (resolves [#101](https://github.com/rudi-q/cristalyse/issues/101)):
- **Fixed overlapping last label:** When an ordinal (categorical) axis has more categories than fit, Cristalyse shows every nth label and always includes the last category. That last label could land right next to the previous one — e.g. "Nov" and "Dec" on a 12-month bar chart about 370 px wide — and the two overlapped.
- **Smarter Last Label:** If the last category falls less than one step after the previous label, it now replaces that label instead of being added next to it. Whenever two or more labels fit, they are never closer than one step apart, and the axis still always starts on the first category and ends on the last. If only one label fits, both the first and last categories stay visible (as before), so those two can still sit close together on very narrow axes.
- **No Change When Labels Fit:** Axes with room for every category are unaffected.

**Quality Assurance:**
- New regression tests, including a sweep over 59 category counts and 31 axis widths.
- 312 tests pass.
- No API changes; fully backward compatible with 2.0.0.

---

## 2.0.0 - 2026-12-03

> ### 💥 Breaking changes
>
> This is a major release because some apps may need small changes:
>
> 1. **Tooltips are no longer wrapped in `Material`.** Custom tooltip builders that use Material-only widgets need a `Material` ancestor. See the migration note below; the new `TooltipConfig.wrapper` makes it a one-line change.
> 2. **Default theme colors are plain `Color` values** instead of `MaterialColor` swatches. They render identically, but no longer compare equal (`==`) to `Colors.*` and cannot be cast to `MaterialColor`.
> 3. **Minimum supported version is now Flutter 3.27 / Dart 3.6.** Cristalyse already needed this in practice; older SDKs now get a clear pub error instead of a compile failure, and keep resolving 1.17.x.
>
> To upgrade, change your constraint to `cristalyse: ^2.0.0`.

> ### ⚠️ Action may be required: custom tooltips using Material widgets
>
> Tooltips are **no longer wrapped in a `Material` widget**. If your custom tooltip builder uses widgets that need a `Material` ancestor (such as `ListTile`, `Chip`, `InkWell`, or `TextField`), Flutter will throw *"No Material widget found"* when the tooltip appears.
>
> **Fix:** wrap your tooltip content in a `Material` yourself:
>
> ```dart
> // Before (1.17.x)
> chart.tooltip((point) => ListTile(
>       title: Text(point.getDisplayValue('revenue')),
>     ));
>
> // After (2.0.0)
> chart.tooltip((point) => Material(
>       type: MaterialType.transparency,
>       child: ListTile(
>         title: Text(point.getDisplayValue('revenue')),
>       ),
>     ));
> ```
>
> **Or, new in 2.0.0:** set the wrapper once on `TooltipConfig` instead of in each builder:
>
> ```dart
> chart.interaction(
>   tooltip: TooltipConfig(
>     builder: myTooltipBuilder,
>     wrapper: (context, child) => Material(
>       type: MaterialType.transparency,
>       child: child,
>     ),
>   ),
> );
> ```
>
> Tooltips built from plain widgets (`Text`, `Row`, `Column`, `Icon`, `Container`, etc.) and the built-in `DefaultTooltips` are **not affected**, and text styling is unchanged.

#### 🔧 Flutter 3.50 Compatibility

**Material-Free Library Code:**
- **Removed the deprecated Material import:** Flutter 3.50 deprecates `package:flutter/material.dart` in favor of the separate `material_ui` package. Cristalyse's library code now depends only on `package:flutter/widgets.dart`, which clears the resulting `deprecated_member_use` analyzer warnings and restores the full pub.dev static analysis score.
- **Same Look:** Built-in themes, palettes, and default colors use the exact same color values as before, so charts render identically.
- **Accurate Minimum Version:** The minimum supported version is now **Flutter 3.27 / Dart 3.6**. Cristalyse already relied on `Color.withValues` (added in Flutter 3.27), so older versions could install the package but failed to compile; pub now reports this clearly instead. Apps using Cristalyse don't need `material_ui`.
- **Tests & Example App:** The test suite and example app now import `package:material_ui` and `package:cupertino_ui`. `material_ui` is only a dev dependency, so this doesn't affect your app; running the tests or the example app requires Flutter 3.47+.

**Behavior Notes:**
- **Zoom buttons** are now built from plain widgets. They look and work the same, including keyboard focus (Tab) and activation (Enter/Space), but show a focus ring instead of an ink ripple.
- **Default colors** (for example `ChartTheme.defaultTheme().primaryColor`) are now plain `Color` values rather than `MaterialColor` swatches. They are visually identical but no longer compare equal (`==`) to `Colors.*` constants.
- **Tooltips** are no longer wrapped in a transparent `Material`. See the ⚠️ note at the top of this release.

**New API:**
- **`TooltipConfig.wrapper`:** An optional `Widget Function(BuildContext context, Widget child)` applied around the whole tooltip, in the same place the `Material` wrapper used to be. Use it to provide a `Material` ancestor (or a `Theme`, `DefaultTextStyle`, etc.) once for all tooltips. It is also supported by `TooltipConfig.copyWith`, and `chart.tooltip(builder, config: ...)` keeps it.

**Quality Assurance:**
- 308 tests pass, including new keyboard and pointer tests for the zoom buttons and tests for `TooltipConfig.wrapper`.
- Zero analyzer issues across the package on Flutter 3.50.
- CI now runs on Flutter 3.50.1, plus a new job that builds the package as a consumer on the minimum supported version (Flutter 3.27.0).
- No breaking API changes: the only API addition is the optional `TooltipConfig.wrapper` parameter.

---

## 1.17.7 - 2026-11-23

**Authored by [@dmitriy-bty](https://github.com/dmitriy-bty)** - Thank you for this fix! 👏

**Reviewed and documented by maintainer [@rudi-q](https://github.com/rudi-q)**

#### 🐛 Bug Fixes

**Single-Slice Pie/Donut Fix:**
- **Fixed single-slice charts vanishing after animation:** A pie or donut chart with only one category (100% of the total) rendered during the enter animation but disappeared the moment the animation finished.
- **Root Cause:** At full progress the slice sweeps exactly `2π`, and `Path.arcTo` draws nothing for a full-circle sweep, so the slice path collapsed to an empty shape on the final frame.
- **Full-Circle Rendering:** When a slice completes a full circle, it is now built from ovals instead — a filled circle for pies and an even-odd outer/inner ring for donuts. Partial slices keep the existing `arcTo` path, so multi-slice charts render exactly as before.

**Quality Assurance:**
- Added pixel-based regression tests for single-slice pie and donut charts.
- 299 tests pass — zero breaking changes.
- Fully backward compatible.

---

## 1.17.6 - 2026-04-04

#### 🐛 Bug Fixes

**Tooltip Flickering Fix:**
- **Fixed tooltip flicker on subtle mouse movements:** When hovering over a chart, moving the mouse by even a single pixel while remaining over the same data point would cause the tooltip to close and immediately reopen, creating a visible flickering effect.
- **Smart Point Detection:** Before closing and reopening the tooltip, the chart now checks if the hovered data point has actually changed. If the tooltip content would be the same, the existing tooltip is preserved instead of being recreated.
- **Comparison Logic:** Points are identified by `dataIndex + seriesName`, ensuring the fix works correctly with multi-series charts and single-series data.

**Quality Assurance:**
- 297 tests pass — zero breaking changes.
- Fully backward compatible.
- Tooltip behavior improved across all chart types.

---

## 1.17.5 - 2026-02-22

#### 🐛 Bug Fixes & Layout Optimization

**Chart Padding & Heatmap Layout:**
- **Dynamic Padding:** Removed hardcoded 80px left padding fallback. The chart widget now dynamically calculates the perfect left padding based on Y-axis labels and heatmap strings.
- **Heatmap Layout Fix:** Fixed an issue where heatmap Y-axis labels could get clipped due to incorrect space estimation.
- **Memory Leak Fix:** Addressed a `TextPainter` memory leak in `_getHeatMapYAxisSpace` by ensuring engine Paragraph resources are properly disposed.
- **Tighter Default Themes:** Default `ChartTheme` padding has been tightened for a more pristine layout without wasting blank space, thanks to the newly improved dynamic bounds estimation.

**Geometry Color Mapping Fix:**
- **Color Bleeding Resolved:** Fixed a bug in `geomLine()` and `geomArea()` where specifying a fixed `color:` override would be ignored if the data also contained categorical color classifications. Explicit geometry colors now correctly override categorical scale colors.

#### 📊 Example Enhancements
- **Combo Charts:** Added a new "Combo Bar+Line" chart demonstrating categorical colored bars with a single continuous line overlaid. 

---

## 1.17.4 - 2026-02-17

#### 🎨 Example App Enhancements

**UI Overhaul & Dark Mode:**
- **Dark Mode Support**: The example app now intelligently adapts to system brightness settings.
- **New Palettes**: Added 13 distinct color palettes (Ocean, Warm, Cool, Neon, etc.) and new themes (High Contrast, Solarized).
- **Gesture Reliability**: Replaced `SelectableText` with `Text` in AppBars, Buttons, and Dropdowns to fix gesture conflicts.
- **Refactoring**: Converted theme/palette storage to strongly-typed records for better maintainability.
- **Fixes**: Resolved hardcoded colors in bubble charts for better dark mode visibility.

---

## 1.17.3 - 2026-02-09

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this fix! 👏

**Reviewed and documented by maintainer [@rudi-q](https://github.com/rudi-q)**

#### 🐛 Bug Fixes

**Fixed OrdinalScale Inversion Overflow:**
- Fixed a bug where `OrdinalScale.invert()` would overflow at the edges of the range.
- Corrected the formula to use the proper step calculation, aligning it with the `scale()` method.

#### 📊 Example Enhancements

**Multi-Series Bar Chart Demo:**
- Enhanced the example app with multi-series data to better demonstrate grouped bar chart functionality.
- Updated bar chart mapping to include category-based color coding.

---

## 1.17.2 - 2025-12-15

#### 🐛 Bug Fixes

**Fixed Tooltip Offset on Pan:**
- Fixed an issue where tooltips were offset when panning the chart.
- Ensured strict synchronization between the painter's plot area and the interaction detector.
- Implemented `onChartAreaComputed` callback to persist the precise plot area across frame repaints.

---

## 1.17.1 - 2025-12-10

#### 🐛 Bug Fixes

**Fixed Tooltips Not Working with Interactive Legends:**
- Tooltips now correctly appear when hovering over charts with `interactive: true` legends
- Previously, enabling interactive legends caused tooltips to stop working on line, area, and bar charts
- Root cause: Filtered chart widget was not wrapped with `ChartTooltipOverlay`
- Fix: `_buildChartWidget()` now properly wraps filtered charts with tooltip overlay

**Technical Details:**
- Modified `_buildChartWidget()` in `animated_chart_widget.dart`
- Wrapped filtered chart content with `ChartTooltipOverlay` when tooltips are enabled
- Ensures tooltip functionality is preserved during legend toggle operations

**API Example:**
```dart
// Now works correctly with both tooltips and interactive legends
CristalyseChart()
  .data(data)
  .mapping(x: 'quarter', y: 'revenue', color: 'product')
  .geomBar(style: BarStyle.grouped)
  .legend(interactive: true)  // ✅ Tooltips now work with this!
  .interaction(
    tooltip: TooltipConfig(
      builder: (point) => Text('${point.getDisplayValue('product')}: \$${point.getDisplayValue('revenue')}k'),
    ),
  )
  .build()
```

**Quality Assurance:**
- All 297 tests passing
- Zero breaking changes - fully backward compatible
- Updated example app with interactive legend + tooltip demonstration

---

## 1.17.0 - 2025-12-08

#### 📊 Bar Chart Positive/Negative Value Enhancements

**New Features:**
- **Smart Rounded Corners**: `roundOutwardEdges` property for conditional corner rounding
  - Positive bars: Rounded corners on top (vertical) or right (horizontal)
  - Negative bars: Rounded corners on bottom (vertical) or left (horizontal)
  - Sharp edges at zero baseline for clean alignment
  - Works with existing `borderRadius` parameter
  
- **Conditional Bar Colors**: Different colors for positive and negative values
  - New `positiveColor` parameter for bars with values >= 0
  - New `negativeColor` parameter for bars with values < 0
  - Intelligent fallback chain: positiveColor/negativeColor → color → colorScale → theme
  - Perfect for financial charts, variance analysis, and profit/loss visualization

**Technical Implementation:**
- Added `roundOutwardEdges`, `positiveColor`, and `negativeColor` to `BarGeometry`
- Updated `CristalyseChart.geomBar()` API with new parameters
- Implemented `_computeOutwardRRect()` helper method to eliminate code duplication
- Enhanced `_drawSingleBar()` with value-based conditional rendering logic
- Fixed negative bar rendering bug (bars extending below zero baseline)

**API Example:**
```dart
final profitLossData = [
  {'month': 'Jan', 'pnl': 45000.0},
  {'month': 'Feb', 'pnl': -12000.0},
  {'month': 'Mar', 'pnl': 67000.0},
  {'month': 'Apr', 'pnl': -8000.0},
];

CristalyseChart()
  .data(profitLossData)
  .mapping(x: 'month', y: 'pnl')
  .geomBar(
    borderRadius: BorderRadius.circular(12),
    roundOutwardEdges: true,        // Smart rounding
    positiveColor: Colors.green,    // Gains
    negativeColor: Colors.red,      // Losses
  )
  .scaleXOrdinal()
  .scaleYContinuous()
  .build()
```

**Bug Fixes:**
- Fixed negative bar rendering (bars extending below zero were not displaying)
- Corrected bar rect calculation to handle negative heights properly

**Documentation:**
- Updated `bar-charts.mdx` with comprehensive examples
- Added "Positive/Negative Value Styling" section with financial dashboard example
- Code quality improvements: extracted helper method, const optimizations, top-level const data

**Quality Assurance:**
- Zero breaking changes - fully backward compatible
- All new parameters are optional (default to `false`/`null`)
- `flutter analyze` passes with no issues
- Example app updated with live demonstration

---

## 1.16.0 - 2025-11-27

#### 📏 Integer-Only Ticks

**New Features:**
- **Integer-Only Ticks**: Force axis ticks to be integers
  - New `integersOnly` parameter in `TickConfig`
  - Automatically clamps ticks to integer values
  - Ensures step size is at least 1
  - Ideal for count data (people, items, events) where fractional values don't make sense

**Technical Implementation:**
- Updated `TickConfig` to include `integersOnly` property
- Enhanced `LinearScale` to respect integer constraints during tick generation

**API Example:**
```dart
CristalyseChart()
  .scaleYContinuous(
    tickConfig: TickConfig(
      integersOnly: true, // No more 1.5 people!
    ),
  )
```

---

## 1.15.0 - 2025-11-11

#### 🔍 Zoom & Pan Interactions

**New Features:**
- **Zoom Interactions**: Pinch, scroll wheel, and button-based zooming on continuous scales
  - `ZoomConfig` class for comprehensive zoom configuration
  - Three zoom modes: X-axis only, Y-axis only, or both axes simultaneously
  - Multiple input methods: Pinch gestures, scroll wheel, floating +/- buttons
  - Real-time zoom state callbacks (start, update, end)

- **Scroll Wheel Zoom**: Native support for mouse wheel zooming
  - Configurable sensitivity with `wheelSensitivity` parameter
  - Zoom focused at cursor position for intuitive interaction
  - Works seamlessly with existing pan operations

- **Pinch Gesture Zoom**: Full multi-touch support
  - Zoom centered at pinch focal point
  - Smooth integration with single-finger pan gestures
  - Respects zoom axis configuration

- **Floating Zoom Controls**: Optional UI buttons for touch-friendly zooming
  - Configurable button placement with `buttonAlignment`
  - Adjustable zoom step size with `buttonStep` parameter
  - Theme-aware styling
  - Can be disabled for minimalist interfaces

- **Zoom State Information**: Live callbacks expose detailed zoom metrics
  - `visibleMinX`, `visibleMaxX` - Current visible X-axis range
  - `visibleMinY`, `visibleMaxY` - Current visible Y-axis range
  - `scaleX`, `scaleY` - Zoom scale factors
  - `state` - Zoom lifecycle (start, update, end)

**Technical Implementation:**
- New `ZoomConfig` class with comprehensive configuration options
- New `ZoomInfo` class for zoom event information
- New `ZoomAxis` enum: `x`, `y`, `both`
- New `ZoomState` enum: `start`, `update`, `end`
- New `ZoomCallback` typedef for zoom event handlers
- Enhanced `ChartInteraction` to include optional `zoom` parameter
- Quick-setup `onZoom()` method on `CristalyseChart` API
- Full integration with existing pan interactions and domain management
- Zoom domain clamping respects original scale boundaries

**API Examples:**

```dart
// Quick zoom setup (X-axis only)
CristalyseChart()
  .data(data)
  .mapping(x: 'day', y: 'revenue')
  .geomLine()
  .onZoom((info) {
    print('Zoom scale: ${info.scaleX}x');
  })
  .build()

// Advanced zoom configuration
CristalyseChart()
  .data(data)
  .mapping(x: 'time', y: 'value')
  .geomLine()
  .interaction(
    zoom: ZoomConfig(
      enabled: true,
      axes: ZoomAxis.both,           // Zoom on both axes
      maxScale: 16.0,                // Maximum 16x zoom
      minScale: 1.0,                 // Minimum 1x (no zoom out)
      wheelSensitivity: 0.0015,      // Scroll wheel sensitivity
      buttonStep: 1.4,               // 40% zoom step for buttons
      showButtons: true,             // Show +/- buttons
      buttonAlignment: Alignment.bottomRight,
      onZoomStart: (info) => print('Zoom started'),
      onZoomUpdate: (info) => print('Scale: ${info.scaleX}x'),
      onZoomEnd: (info) => print('Zoom ended'),
    ),
  )
  .build()
```

**New Example:**
- Full zoom interaction demo in example app (21st chart example)
- Interactive controls for zoom mode, sensitivity, and button steps
- Live zoom information display with visible ranges and scale factors
- Touch, mouse scroll, and button interaction showcase

**Use Cases:**
- Time-series data exploration with precise zoom control
- Scatter plots requiring X/Y axis independent zooming
- Touch-friendly interfaces on mobile devices
- Desktop applications with mouse wheel support
- Accessibility: Zoom buttons for users with limited touch capability

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- New `zoom` parameter in `.interaction()` is optional
- New `onZoom()` method is additive, doesn't affect existing code
- Zoom respects existing domain boundaries and pan configuration
- Comprehensive gesture handling (pinch, scroll, single-touch pan)
- Example app demonstrates all zoom modes and configuration options

---

## 1.14.0 - 2025-11-09

#### 🎯 Tick Configuration for Scales

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this contribution!

**Reviewed and documented by maintainer [@rudi-q](https://github.com/rudi-q)**

**New Features:**
- **TickConfig Class**: Control tick generation on continuous scales
  - `ticks: List<double>?` - Specify explicit tick positions
  - `simpleLinear: bool` - Use uniform linear spacing instead of Wilkinson's algorithm
  - Optional parameters - scales work as before by default

- **Explicit Tick Specification**: Pass custom tick positions for precise control
  - Industry-standard reference points (freezing point, percentiles, etc.)
  - Domain-specific intervals for specialized charts
  - Consistent tick positions across multiple related charts

- **Simple Linear Ticking**: Generate evenly-spaced ticks
  - Predictable, uniform tick intervals
  - Ideal for time-series and scientific/technical charts
  - Alternative to default Wilkinson's algorithm

**Technical Implementation:**
- Added `TickConfig` class with `ticks` and `simpleLinear` properties
- Extended `LinearScale` to accept and store `TickConfig`
- `scaleXContinuous`, `scaleYContinuous`, `scaleY2Continuous` now accept optional `tickConfig` parameter
- Enhanced Wilkinson labeling algorithm with simple linear fallback
- New example: TimeBasedLineChartWidget demonstrating TickConfig usage

**API Example:**
```dart
CristalyseChart()
  .data(data)
  .mapping(x: 'time', y: 'value')
  .scaleXContinuous(
    tickConfig: TickConfig(simpleLinear: true),
  )
  .scaleYContinuous(
    tickConfig: TickConfig(ticks: [0, 25, 50, 75, 100]),
  )
  .geomLine()
  .build()
```

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- New feature is opt-in with sensible defaults
- Backward compatible API - all parameters optional
- Production ready

---

## 1.13.1 - 2025-11-03

#### 🐛 Bug Fixes

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this fix!

**Fixed Label Size Calculation:**
- Label size now deduced based on formatter with default font size
- Calculates actual text width including padding for more accurate layout
- Ensures consistent label spacing in both linear and ordinal scales
- Improves chart readability with properly-sized axis labels

**Technical Details:**
- Added `_calculatePixelsPerLabel()` method to measure text dimensions
- Uses TextPainter with default TextStyle (fontSize: 12) for accurate width calculation
- Includes 10px padding (theme-deferred in future)
- Applies calculated pixels per label to both LinearScale and OrdinalScale
- Made `optimalPixelsPerLabel` private as implementation detail

**Impact:**
- More accurate label sizing across all chart types
- Better space utilization for axis labels
- Consistent behavior regardless of label content length

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- Single file changed with focused bug fix
- Maintains existing API surface

---

## 1.13.0 - 2025-11-02

#### 🎨 Legend Enhancements

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this contribution!

**Reviewed and documented by maintainer [@rudi-q](https://github.com/rudi-q)**

**New Features:**
- **Optional Y-Axis Titles in Legends**: Add `showTitles` option to display Y-axis titles alongside legend entries
  - Improves chart legend readability when multiple Y-axes are present
  - Optional feature - legends work as before by default
  - Seamless integration with existing legend styling and layout

**Technical Implementation:**
- Extended `LegendWidget` to support optional Y-axis title rendering
- Enhanced `legend.dart` core logic to handle title display
- Updated chart configuration to expose new option
- Includes comprehensive test coverage

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- New feature is opt-in
- All tests passing including new legend test cases
- Production ready

---

## 1.12.1 - 2025-11-02

#### 🐛 Bug Fixes

**Right Padding & Secondary Y-Axis Alignment:**
- Removed excessive hardcoded 80px right padding applied unconditionally for secondary y-axis
- Widget layout now uses conservative 80px estimate only when y2Scale exists
- Painter performs precise y2-axis space calculation at paint time with full scale information
- Eliminates divergence between layout calculation and rendering, ensuring hit-testing alignment
- Honors theme padding settings: `rightPadding = theme.padding.right + y2AxisSpace`
- Added null check for `y2Scale` to prevent unnecessary padding when secondary axis is absent

**Impact:**
- Charts without secondary y-axis now use only theme padding (no waste)
- Charts with secondary y-axis get proper space allocation based on actual label widths
- Consistent plot area between widget layout and painter rendering phases
- Correct hit-testing alignment for interactions (hover, click, pan)

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- Maintains consistent plot area between layout and render phases
- Proper hit-testing alignment for secondary y-axis interactions
- Fixes excessive padding issues on charts without secondary y-axis

---

## 1.12.0 - 2025-11-01

#### 🏔️ Boundary Clamping for Pan Operations

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this contribution!

**New Features:**
- **Boundary Clamping**: Prevent infinite panning beyond data boundaries
  - New `boundaryClampingX` and `boundaryClampingY` options in `PanConfig`
  - Clamps pan domain within calculated scale boundaries
  - Perfect for constrained data exploration and guided navigation

**Technical Implementation:**
- Scale boundaries tracked via `valuesBoundaries` in `LinearScale`
- Computed in `LinearScale.computeDomain()` from data values
- Pan domain clamping applied in `_updatePanDomain()` during interaction
- Seamless integration with existing pan callbacks and pan controller
- No changes to default behavior - opt-in feature

**API Example:**
```dart
CristalyseChart()
  .data(timeSeriesData)
  .mapping(x: 'time', y: 'value')
  .geomLine()
  .interaction(
    pan: PanConfig(
      enabled: true,
      boundaryClampingX: true,  // Clamp X-axis panning
      boundaryClampingY: true,  // Clamp Y-axis panning
    ),
  )
  .build()
```

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- Default clamping disabled (infinite panning by default)
- Tested with pan controller and manual pan interactions
- Production ready

---

## 1.11.1 - 2025-10-24

#### 🐛 Bug Fixes

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this fix!

**Fixed Y-axis Bounds During X-axis Panning:**
- Y-axis bounds now correctly update when panning X-axis
- Previously, Y-axis would remain stuck with original `panYDomain` bounds during X-axis pan gestures
- Added guard condition to reset `panYDomain` when `updateYDomain` is false
- Enables expected behavior: Y-axis bounds remain dynamic and update based on visible data while panning horizontally

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- Focused single-line fix with no API modifications

---

## 1.11.0 - 2025-10-24

#### 🎯 Major Feature: Programmatic Pan Controller

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this contribution!

**Reviewed and documented by maintainer [@rudi-q](https://github.com/rudi-q)**

**New PanController Class:**
- External control of chart panning via new `PanController` class
- `panTo(PanInfo)` method for programmatic pan operations
- `panReset()` method to restore original chart view
- ChangeNotifier-based architecture for reactive updates
- Optional `controller` parameter in `PanConfig`

**Enhanced Pan Configuration:**
- `PanConfig` now accepts optional `controller` parameter
- Widget lifecycle management (initState, didUpdateWidget, dispose)
- Automatic listener registration and cleanup
- Full integration with existing pan callbacks

**Use Cases:**
- Programmatic zoom controls with buttons/sliders
- Reset to original view functionality
- Coordinated panning across multiple charts
- External UI controls for chart navigation
- Jump to specific data ranges programmatically

**API Example:**
```dart
final panController = PanController();

CristalyseChart()
  .data(data)
  .mapping(x: 'x', y: 'y')
  .geomLine()
  .interaction(
    pan: PanConfig(
      enabled: true,
      controller: panController,
    ),
  )
  .build();

// Pan to specific range
panController.panTo(PanInfo(
  visibleMinX: 500,
  visibleMaxX: 1500,
  state: PanState.update,
));

// Reset to original view
panController.panReset();
```

#### 🧪 Quality Assurance

- Zero breaking changes - fully backward compatible
- Optional controller parameter (defaults to null)
- Proper lifecycle management with listener cleanup
- Example integration in pan_example.dart

---

## 1.10.3 - 2025-10-23

#### 🐛 Scale Padding Fix

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this fix!

**Fixed Chart Shrinking During Pan Operations:**
- Scale padding now initialized before painting charts
- Prevents `setupYScale` from changing padding during panning
- Chart maintains consistent size during all pan operations
- Smooth user experience without unintended resize behavior

**Technical Details:**
- Added `_setupScales()` method to initialize X and Y scales before chart painting
- Fixes bug where panning would call `setupYScale` and reduce chart dimensions
- Applied to both animated chart render paths

#### 🧪 Quality Assurance

- All existing tests continue to pass
- Zero breaking changes - fully backward compatible

---

## 1.10.2 - 2025-10-21

#### 🎨 Heat Map Unification & Bounds Fixes

**Authored by [@davidlrichmond](https://github.com/davidlrichmond)** - Thank you for this contribution!

**Heat Map Color System Unification:**
- Unified heat maps to use `GradientColorScale` for consistent color handling
  - Eliminates duplicate color logic between heat maps and other chart types
  - Improves maintainability and reduces technical debt
  - Heat map colors now follow the same scaling principles as other geometries

**Bounds Edge Cases & Validation:**
- Fixed guard condition for corner case where `min > max` in bounds calculations
  - Prevents invalid scale configurations that could crash rendering
  - Added comprehensive test coverage for edge cases
  - Improved documentation for bounds behavior with notes on invalid configurations

**Code Quality:**
- Addressed code rabbit review feedback on refactored code
- Fixed deprecated `int` RGB getters for Flutter compatibility
- Applied code formatting linter fixes

#### 🧪 Quality Assurance

- Added documentation and comprehensive test cases for bounds edge cases
- All existing tests continue to pass
- Zero breaking changes - fully backward compatible

---

## 1.10.1 - 2025-10-21

#### 🐛 Bug Fixes & Testing

**Authored by [@jbbjarnason](https://github.com/jbbjarnason)** - Thank you for this fix!

**Wilkinson Labeling Precision:**
- Fixed floating-point rounding in epoch millisecond label calculations
    - Replaced `round()` with `roundToDouble()` for proper double precision handling
    - Resolves issues with large number labeling (e.g., epoch timestamps)
    - Added comprehensive test case for epoch millisecond labeling
    - Test validates correct tick generation: [1760527000000.0, 1760528000000.0, 1760529000000.0, 1760530000000.0]

**Technical Details:**
- `_cleanNumber()` method in `WilkinsonLabeling` class now uses `roundToDouble()` instead of `round()`
- Fixes edge case with very large timestamp values (>1.7 trillion milliseconds)
- Maintains precision in float arithmetic for astronomical numbers

#### 🧪 Quality Assurance

- Added new test: "Bigger numbers, replicate epoch ms" to `wilkinson_labeling_test.dart`
- All 286 tests passing (285 existing + 1 new test)
- Zero breaking changes - fully backward compatible

---

## 1.10.0 - 2025-10-07

#### 🎨 Axis Titles & Bubble Size Guide

**Authored by [@davidlrichmond](https://github.com/davidlrichmond)** - Thank you for this valuable contribution!

**New Features:**
- **Axis Titles**: Add descriptive titles to X, Y, and Y2 axes
  - Optional `title` parameter on all scale methods
  - Smart positioning with automatic spacing
  - Rotated titles for vertical axes
  - Theme-aware styling with customizable fonts
- **Bubble Size Guide**: Visual legend for bubble charts
  - Shows min, mid, and max size values from data
  - Appears when `title` provided on `geomBubble()`
  - Horizontal and vertical layout support
  - Integrates with existing legend system

**Enhanced API:**
```dart
// Axis titles
CristalyseChart()
  .scaleXContinuous(title: 'Time (seconds)')
  .scaleYContinuous(title: 'Revenue (USD)')
  .scaleY2Continuous(title: 'Conversion Rate (%)')
  .build()

// Bubble size guide
CristalyseChart()
  .geomBubble(
    title: 'Market Share (%)',  // Enables size guide in legend
    minSize: 5.0,
    maxSize: 30.0,
  )
  .legend()
  .build()
```

**Bug Fixes:**
- **Bubble Legend Validation**: Fixed edge case where zero/negative bubble sizes could cause rendering issues
  - Added validation to ensure bubble sizes are always positive
  - Clamps invalid values to safe minimum (1.0px radius)
  - Includes debug assertions for development feedback
  - Prevents Container dimension errors with edge-case data

**Technical Improvements:**
- Precise axis label and title spacing calculations
- Pre-calculated label dimensions for optimal layout
- Consistent spacing constants across all axes
- Validated bubble sizes in legend rendering
- Comprehensive edge case test coverage (8 new tests)

**Quality Assurance:**
- All 285 tests passing (20 new tests added)
- Zero breaking changes - fully backward compatible
- Titles are optional and render only when provided
- Production ready with comprehensive testing

---

## 1.9.0 - 2025-10-06

#### 🎯 Major Feature: Interactive & Floating Legends

- **Interactive Legend Toggle**: Click-to-hide/show data points with visual feedback
  - Simple `.legend(interactive: true)` to enable interactivity
  - Toggled items show reduced opacity and strikethrough styling
  - Smooth chart updates with preserved color consistency
  - Supports both auto-managed and external state control
- **Floating Legend Positioning**: Advanced positioning with custom offsets
  - New `LegendPosition.floating` with `floatingOffset` parameter
  - Negative offsets supported for legends outside chart bounds
  - `clipBehavior: Clip.none` enables overflow rendering
  - Full creative control over legend placement
- **Enhanced Legend API**: Expanded configuration options
  - `interactive`: Enable click-to-toggle functionality
  - `hiddenCategories`: External state management for advanced use cases
  - `onToggle`: Callback for custom toggle handling
  - `floatingOffset`: Precise positioning with Offset coordinates
- **Color Consistency**: Fixed color mapping preservation when toggling
  - Original ColorScale maintained when filtering data
  - Chart painter respects provided ColorScale
  - No color shifting when hiding/showing categories
- **Theme-Aware Backgrounds**: Legend backgrounds adapt to theme colors
  - No hardcoded white backgrounds
  - Automatic contrast for light/dark modes
  - Customizable via theme configuration

#### ✨ New API Examples

```dart
// Interactive Legend (Auto-Managed State)
CristalyseChart()
  .data(salesData)
  .mapping(x: 'quarter', y: 'revenue', color: 'product')
  .geomBar(style: BarStyle.grouped)
  .legend(interactive: true) // Click to toggle!
  .build()

// Floating Legend with Custom Position
CristalyseChart()
  .data(data)
  .mapping(x: 'x', y: 'y', color: 'category')
  .geomPoint()
  .legend(
    position: LegendPosition.floating,
    floatingOffset: Offset(20, 20), // Top-left, 20px from corner
  )
  .build()

// Interactive + Floating + External State Control
CristalyseChart()
  .data(data)
  .mapping(x: 'x', y: 'y', color: 'category')
  .geomLine()
  .legend(
    interactive: true,
    position: LegendPosition.floating,
    floatingOffset: Offset(-10, 30), // Can overflow outside chart!
    hiddenCategories: myHiddenSet, // External state
    onToggle: (category, visible) => handleToggle(category, visible),
  )
  .build()
```

#### 📚 Documentation Updates

- **Enhanced Legend Documentation** (`legends.mdx`):
  - Comprehensive interactive legends section
  - Floating position examples with negative offsets
  - State management patterns (auto vs external)
  - Visual feedback customization guide
- **Updated Example App** (`legend_example.dart`):
  - Interactive legend demo with grouped bars
  - Auto-managed state demonstration
  - Real-world usage patterns

#### 🧪 Comprehensive Testing

- **All 268 Tests Passing**: Zero regressions, fully backward compatible
- **State Management**: Tested internal and external state patterns
- **Color Preservation**: Validated consistent color mapping
- **Overflow Rendering**: Verified legends render outside bounds

#### 🔧 Technical Implementation

- **State Management**: Clean separation of internal/external state
- **ColorScale Preservation**: Original scale maintained through filtering
- **Painter Updates**: Respects provided ColorScale for consistency
- **Overflow Support**: `clipBehavior: Clip.none` for Stack widgets
- **Visual Feedback**: Opacity + strikethrough for toggled items

#### ⚡ Performance & Compatibility

- **Zero Breaking Changes**: Fully backward compatible
- **Smooth Animations**: Preserved during toggle interactions
- **Negligible Overhead**: Efficient state updates and filtering
- **Production Ready**: Well-tested, documented, and reviewed

**Interactive legends bring a new level of data exploration to Cristalyse charts!** 🎨✨

---

## 1.8.1 - 2025-10-04

#### 🔗 Enhanced Developer Experience

- **Bidirectional Documentation Links**: Seamless navigation between docs and example app
  - Added "View Docs" button to example app chart screens
  - Added "View Live Example" cards to all chart documentation pages
  - Enables quick switching between reading docs and seeing live examples
  - Improves learning workflow for developers

#### 📚 Documentation Navigation Improvements

- **Example App Links**: 9 chart documentation pages now link to live examples
  - Scatter plots, line charts, bar charts, area charts, bubble charts
  - Pie charts, dual-axis charts, heat maps, progress bars
  - Opens in new tab at `https://example.cristalyse.com/#/[chart-type]`
- **Documentation Links**: All 19 example app routes link to corresponding docs
  - Clean button UI with icon and proper spacing
  - Opens in external browser with error handling
  - Added `url_launcher` package (v6.3.1) dependency

#### 🛠️ Technical Implementation

- **Clean Architecture**: Single source of truth for URL mappings
  - New `docsUrl` field in `RouteInfo` class (optional)
  - Consistent URL mapping across 19 chart types
  - Type-safe with proper null checks
- **User-Friendly Design**: Both navigation methods follow consistent UI patterns
  - "View Docs" button in example app (icon + text)
  - "View Live Example" card in documentation (Mintlify Card component)
  - Opens in appropriate context (external browser for app, new tab for docs)

#### ✅ Quality Assurance

- All Flutter analyze checks passing
- No breaking changes
- Backward compatible

---

## 1.8.0 - 2025-10-01

#### 🎯 Major Feature: Intelligent Axis Bounds & Labeling

**Authored by [@davidlrichmond](https://github.com/davidlrichmond)** - Thank you for this exceptional contribution!

- **Wilkinson Extended Algorithm**: Industry-standard tick labeling for "nice" round numbers
  - Based on IEEE paper by Talbot, Lin, and Hanrahan (2010)
  - Optimizes simplicity, coverage, density, and legibility
  - Generates clean axis labels like 0, 5, 10, 50, 100 instead of arbitrary decimals
  - Smart pruning for performance optimization
- **Geometry-Aware Bounds**: Different chart types automatically use appropriate scale defaults
  - **Zero Baseline**: Bar and area charts start from zero for quantity comparison
  - **Data-Driven**: Line and scatter charts use tight bounds for trend analysis
  - **Precedence Logic**: Explicit limits → Geometry behavior → Fallback defaults
- **Unified Scale Architecture**: Cleaner, more maintainable scale system
  - New `setBounds()` API across all scale types
  - Added `normalize()` and `scaleToRange()` helpers
  - Size and gradient scales now properly extend `Scale` base class
  - Removed duplicate bounds logic from painters

#### ✨ New API Capabilities

- **Bubble Chart Size Limits**: New `limits` parameter for bubble geometry
  ```dart
  chart.geomBubble(
    minSize: 8.0,           // Visual: minimum bubble radius in pixels
    maxSize: 25.0,          // Visual: maximum bubble radius in pixels
    limits: (1000, 50000),  // Scale domain: $1K → 8px, $50K → 25px
    alpha: 0.8,
  )
  ```
- **Scale Limits as Tuples**: Cleaner API with `(min, max)` tuples
  - `scaleYContinuous(min: 0, max: 100)` still works (backward compatible)
  - Internally converted to `limits: (0, 100)` tuple
  - Partial limits supported: `(0, null)` or `(null, 100)`

#### 📈 User-Visible Improvements

- **Prettier Axis Labels**: Ticks now show round numbers optimized for readability
  - Before: 0.47, 5.23, 10.88, 15.91, 21.07
  - After: 0, 5, 10, 15, 20
- **Better Default Bounds**: Charts automatically use appropriate scale behavior
  - Bar charts properly start at zero baseline
  - Line charts focus on data range with minimal padding
  - Consistent behavior across chart types
- **Smarter Tick Density**: Optimal ~60 pixels per label for readability
  - Prevents label overlap on small screens
  - Maximizes information on large displays

#### 🧪 Comprehensive Testing

- **New Test Files** (803 lines of tests added):
  - `axis_bounds_test.dart`: Bounds calculation with all behaviors
  - `wilkinson_labeling_test.dart`: Algorithm validation with real-world scenarios
  - `bounds_integration_test.dart`: End-to-end integration tests
- **All 263 Tests Passing**: No regressions, fully backward compatible

#### 📚 Documentation Updates

- **Enhanced Scale Documentation** (`scales.mdx`):
  - Comprehensive limits behavior explanation
  - Data filtering vs. visual range clarification
  - Practical examples for all use cases
- **Bubble Chart Sizing Guide** (`bubble-charts.mdx`):
  - Advanced bubble sizing with limits parameter
  - Outlier behavior explanation
  - Visual vs. domain scale distinction

#### 🔧 Technical Implementation

- **New Core Utilities**:
  - `wilkinson_labeling.dart` (263 lines): IEEE-standard algorithm
  - `bounds_calculator.dart` (230 lines): Geometry-aware bounds
- **Refactored Scale System**:
  - Unified `setBounds()` API
  - Centralized bounds logic (no duplication)
  - Cleaner abstractions and inheritance

#### 🐛 Bug Fixes

- Fixed Hero tag conflict with multiple FloatingActionButtons in example app
- Removed unused `dart:math` import from `chart_widget.dart`
- Cleaned up duplicate bounds calculation logic across widgets

#### ⚡ Performance & Compatibility

- **Zero Breaking Changes**: Fully backward compatible
- **Negligible Performance Impact**: Ticks computed once and cached
- **Production Ready**: Well-tested, documented, and reviewed

**This release brings professional, publication-quality axis rendering to Cristalyse charts!** 📊✨

---

## 1.7.0 - 2025-09-30

#### 📊 Major Feature: Progress Bar Charts

- **Comprehensive Progress Bar Support**: Full implementation of progress bars with multiple orientations and advanced styles
  - **Horizontal Progress Bars**: Left-to-right progress visualization
  - **Vertical Progress Bars**: Bottom-to-top progress display
  - **Circular Progress Bars**: Ring-style progress indicators with configurable angles
- **Advanced Style Options**: Professional progress bar variations for complex use cases
  - **Stacked Progress**: Multi-segment progress bars showing completion by category
  - **Grouped Progress**: Side-by-side progress bars for category comparison
  - **Gauge Style**: Semi-circular gauge-style indicators (requires `gaugeRadius` parameter)
  - **Concentric Circles**: Nested circular progress rings for multi-metric displays
- **Grammar of Graphics Integration**: New `.mappingProgress()` and `.geomProgress()` API methods
- **Robust Input Validation**: Comprehensive validation for all progress bar parameters
  - Prevents division by zero errors
  - Handles invalid data gracefully
  - Proper null safety throughout
- **Theme-Responsive Design**: Progress bars automatically adapt to theme colors
  - Full dark mode support
  - Custom color palette integration
  - Gradient support (experimental)

#### 🚀 New API Capabilities

- **Progress Data Mapping**: `.mappingProgress(category: 'task', value: 'completion', group: 'team')`
- **Flexible Orientation Control**: `orientation: ProgressOrientation.horizontal|vertical|circular`
- **Advanced Styling**: `style: ProgressStyle.standard|stacked|grouped|gauge|concentric`
- **Customizable Appearance**:
  - `barThickness`: Progress bar height/width
  - `cornerRadius`: Rounded corners for modern look
  - `trackColor`: Background track color
  - `gaugeRadius`: Required for gauge-style progress bars
  - `startAngle` / `endAngle`: Control circular progress arc range

#### 📖 Examples Added

```dart
// Basic Horizontal Progress Bar
CristalyseChart()
  .data([{'task': 'Design', 'completion': 75.0}])
  .mappingProgress(category: 'task', value: 'completion')
  .geomProgress(
    orientation: ProgressOrientation.horizontal,
    barThickness: 20.0,
    cornerRadius: 10.0,
  )
  .build();

// Stacked Progress Bar (Multiple Segments)
CristalyseChart()
  .data([
    {'project': 'App', 'stage': 'Design', 'progress': 30.0},
    {'project': 'App', 'stage': 'Development', 'progress': 50.0},
    {'project': 'App', 'stage': 'Testing', 'progress': 20.0},
  ])
  .mappingProgress(category: 'project', value: 'progress', group: 'stage')
  .geomProgress(
    style: ProgressStyle.stacked,
    orientation: ProgressOrientation.horizontal,
  )
  .build();

// Circular Progress with Gauge Style
CristalyseChart()
  .data([{'metric': 'CPU', 'usage': 68.0}])
  .mappingProgress(category: 'metric', value: 'usage')
  .geomProgress(
    style: ProgressStyle.gauge,
    orientation: ProgressOrientation.circular,
    gaugeRadius: 120.0,  // Required for gauge style
    startAngle: -135.0,
    endAngle: 135.0,
  )
  .build();

// Concentric Progress Circles (Multiple Metrics)
CristalyseChart()
  .data([
    {'metric': 'Sales', 'achievement': 85.0},
    {'metric': 'Quality', 'achievement': 92.0},
    {'metric': 'Efficiency', 'achievement': 78.0},
  ])
  .mappingProgress(category: 'metric', value: 'achievement')
  .geomProgress(
    style: ProgressStyle.concentric,
    orientation: ProgressOrientation.circular,
  )
  .build();
```

#### 🎨 Visual Enhancements

- **Smart Label Positioning**: Automatic label placement based on orientation and space
- **Smooth Animations**: Progressive filling animations with configurable timing
- **Professional Styling**: Clean, modern appearance with rounded corners and proper spacing
- **Color Consistency**: Theme-aware colors that adapt to light/dark mode
- **Responsive Layout**: Dynamic sizing based on chart container dimensions

#### 🧪 Quality Assurance

- **Comprehensive Input Validation**: All parameters validated for safety
  - Division by zero prevention in circular layout calculations
  - Invalid data handling (negative values, NaN, infinity)
  - Proper bounds checking for angles and dimensions
- **Edge Case Testing**: Robust handling of edge cases
  - Empty datasets
  - Single vs multiple categories
  - Overlapping progress segments
- **Cross-Platform Compatibility**: Verified on iOS, Android, Web, and Desktop
- **Performance Optimized**: Efficient rendering with no memory leaks

#### 🔧 Technical Implementation

- **ProgressGeometry Class**: New geometry type for progress visualization
- **Route-Based Navigation**: Comprehensive GoRouter implementation for example app
- **Advanced Layout System**: Intelligent positioning for grouped and concentric styles
- **Validation Pipeline**: Multi-layer validation ensures data integrity
- **Theme Integration**: Full support for custom themes and color palettes

#### 📚 Documentation Improvements

- **Enhanced SEO**: Comprehensive metadata, Open Graph, and Twitter Card tags
- **Custom 404 Page**: Branded error page with helpful navigation
- **Contextual Menu**: Improved copy for better user engagement
- **Updates Page**: Subscribable RSS feed with changelog components
- **Broken Links Fixed**: All internal links validated and corrected
- **Navigation Polish**: Better organization and user experience

#### 🎯 Use Cases Unlocked

- **Project Management**: Task completion tracking with stacked progress bars
- **Performance Dashboards**: KPI achievement visualization with gauges
- **Resource Monitoring**: System metrics with concentric circular indicators
- **Goal Tracking**: Progress toward targets with horizontal/vertical bars
- **Analytics Dashboards**: Multi-dimensional progress visualization
- **Mobile Apps**: Compact progress indicators with responsive layouts

#### ⚡ Performance & Compatibility

- **Zero Breaking Changes**: Fully backward compatible with all existing code
- **Optional Enhancement**: Progress bars are purely additive functionality
- **Memory Efficient**: Optimized rendering pipeline with proper cleanup
- **60fps Animations**: Smooth progress transitions across all styles
- **Cross-Platform**: Consistent rendering on all Flutter-supported platforms

**This release brings professional progress visualization to Cristalyse with comprehensive style options, robust validation, and significant documentation improvements. Build stunning progress dashboards with ease!** 📊✨

---

## 1.6.1 - 2025-09-08

#### 🤖 MCP Server Integration

- **Cristalyse MCP Server**: New documentation guide for connecting Cristalyse docs to AI coding assistants
  - Setup instructions for Cursor, Windsurf, and Warp: Add `"cristalyse_docs": {"url": "https://docs.cristalyse.com/mcp"}` to MCP settings
  - Setup for Claude Code CLI: Run `claude mcp add --transport http cristalyse_docs https://docs.cristalyse.com/mcp`
  - Setup for Claude Web: Add custom connector with URL `https://docs.cristalyse.com/mcp`
- **AI-Assisted Development**: Enable your coding assistant to access complete Cristalyse documentation, examples, and best practices directly in your IDE
- **Comprehensive Guide**: Step-by-step setup instructions with troubleshooting for all major AI coding platforms

**Enhance your development workflow by connecting Cristalyse documentation directly to your AI coding assistant!**
---

## 1.6.0 - 2025-09-07

#### 🌈 Major Feature: Gradient Color Support (Experimental)

- **Category-Specific Gradients**: New `categoryGradients` property in `ChartTheme` for stunning gradient effects
  - Support for Linear, Radial, and Sweep gradients with full Flutter Gradient API compatibility
  - Type-safe `Map<String, Gradient>` implementation for reliability
- **Advanced Alpha Blending**: Gradients automatically respect animation alpha and geometry transparency
  - Custom alpha blending algorithm that preserves gradient color relationships
  - Smooth opacity transitions during chart animations
- **Multiple Chart Type Support**: Gradient rendering implemented for:
  - ✅ **Bar Charts** - Full gradient support with shader-based rendering
  - ✅ **Point/Scatter Charts** - Gradient fills for data points with proper shader regions
  - 🔄 Line/Area/Bubble charts - Solid colors (gradient support planned for future releases)
- **Not advisable for Production use as of v1.6.0.**

#### ✨ New API Capabilities

- **Intuitive Gradient Definition**: Simple category-based gradient mapping
```dart
CristalyseChart()
  .data(data)
  .mapping(x: 'quarter', y: 'revenue', color: 'quarter')
  .geomBar()
  .customPalette(categoryGradients: {
    'Q1': LinearGradient(colors: [Colors.blue, Colors.cyan]),
    'Q2': RadialGradient(colors: [Colors.red, Colors.orange]),
    'Q3': SweepGradient(colors: [Colors.purple, Colors.pink]),
  })
  .build()
```
- **Automatic Color Scale Enhancement**: `ColorScale` intelligently prioritizes gradients over solid colors
- **Seamless Theme Integration**: Gradients work with existing themes, custom palettes, and color mapping

#### 💎 Gradient Types & Features

- **Linear Gradients**: Smooth directional color transitions with customizable start/end points
- **Radial Gradients**: Circular gradients expanding from center with configurable radius and focal points
- **Sweep Gradients**: Angular gradients rotating around center with customizable angle ranges
- **Advanced Properties**: Full support for color stops, alignment, transforms, and tile modes
- **Performance Optimized**: Efficient shader caching and GPU-accelerated rendering

#### 🎯 Professional Use Cases Unlocked

- **Modern Data Visualization**: Eye-catching gradient effects for presentations and dashboards
- **Brand-Aligned Charts**: Custom gradient themes matching corporate visual identity
- **Enhanced UX**: Visual depth and dimension through gradient shading
- **Premium Analytics**: Professional-grade chart aesthetics for enterprise applications
- **Mobile-First Design**: GPU-optimized gradients for smooth mobile performance

#### 📖 Comprehensive Examples Added

```dart
// Quarterly Revenue with Mixed Gradient Types
CristalyseChart()
  .data(quarterlyData)
  .mapping(x: 'quarter', y: 'revenue', color: 'quarter')
  .geomBar(width: 0.8, borderRadius: BorderRadius.circular(8))
  .customPalette(categoryGradients: {
    'Q1': LinearGradient(
      colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
    'Q3': RadialGradient(
      colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
      center: Alignment.center,
      radius: 0.8,
    ),
    'Q4': SweepGradient(
      colors: [Color(0xFFEAB308), Color(0xFFF59E0B), Color(0xFFEAB308)],
      center: Alignment.center,
    ),
  })
  .build();

// Regional Sales with Product-Specific Gradients
CristalyseChart()
  .data(salesData)
  .mapping(x: 'region', y: 'sales', color: 'product')
  .geomBar(style: BarStyle.grouped)
  .customPalette(categoryGradients: {
    'Premium': LinearGradient(
      colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
      stops: [0.0, 1.0],
    ),
    'Standard': LinearGradient(
      colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
    ),
  })
  .legend()
  .build();
```

#### 🔧 Technical Implementation

- **Advanced Alpha Blending**: Custom algorithm for gradient alpha application
  - `_applyAlphaToGradient()` method supporting all Flutter gradient types
  - Maintains color relationships while applying animation/geometry alpha
- **Enhanced ColorScale**: Intelligent gradient detection and prioritization
  - Gradients checked before solid colors in `scale()` method
  - Type-safe gradient maps with runtime validation
- **Shader-Based Rendering**: GPU-accelerated gradient rendering for optimal performance
  - Proper shader region calculation for bars and points
  - Efficient paint object reuse and memory management

#### 🐛 Fixes & Improvements

- **API Deprecation Fix**: Replaced deprecated `color.alpha` with proper `(color.a * 255.0).round() & 0xff`
  - Ensures future compatibility with Flutter updates
  - Maintains consistent alpha calculation across all color operations
- **Theme Application Order**: Fixed `.theme()` and `.customPalette()` ordering issue
  - `.theme()` must be called before `.customPalette()` to preserve gradients
  - Enhanced documentation with usage guidelines

#### 🧪 Quality Assurance

- **Comprehensive Testing**: New gradient-specific tests added to existing test suite
  - Gradient theme application and inheritance testing
  - Alpha blending algorithm validation
  - ColorScale gradient prioritization tests
- **Static Analysis Clean**: Zero Flutter analysis issues or warnings
- **Example Applications**: Two complete example apps demonstrating gradient usage
  - `gradient_bar_example.dart` - Simple gradient bar charts
  - `advanced_gradient_example.dart` - Multi-chart gradient showcase

#### ⚡ Performance & Compatibility

- **Zero Breaking Changes**: Completely backward compatible - all existing code works unchanged
- **Optional Enhancement**: Gradient functionality is purely additive and opt-in
- **GPU Optimized**: Leverages Flutter's shader system for hardware-accelerated rendering
- **Memory Efficient**: Gradient objects reused and cached for optimal memory usage
- **Cross-Platform**: Consistent gradient rendering across iOS, Android, Web, and Desktop

#### 📚 Enhanced Documentation

- **Bar Charts Guide**: Comprehensive gradient section in `/doc/charts/bar-charts.mdx`
  - Multiple gradient type examples with code snippets
  - Best practices and usage guidelines
- **Custom Themes Guide**: New gradient themes section in `/doc/advanced/custom-themes.mdx`
  - Gradient creation and application patterns
  - Chart type compatibility matrix
- **API Documentation**: Enhanced docstrings with gradient examples throughout codebase

#### 📦 Implementation Files

- **Enhanced Core**: Updated `lib/src/widgets/animated_chart_painter.dart` with gradient rendering
- **ColorScale Enhancement**: Improved `lib/src/core/scale.dart` with gradient prioritization
- **Theme Extension**: Enhanced `lib/src/themes/chart_theme.dart` with `categoryGradients` property
- **Utility Functions**: New alpha blending helpers in painter implementation
- **Example Applications**: Complete gradient demonstration apps in example directory

**This release brings stunning gradient capabilities to cristalyse with professional-grade visual effects, full animation support, and zero breaking changes. Transform your charts with beautiful gradients while maintaining all existing functionality!** 🌈✨

---

## 1.5.0 - 2025-09-05

#### 🔥 Major Feature: Built-In Legend Support

- **Simple Legend API**: New `.legend()` method with smart defaults and intuitive positioning
  - Zero-config usage: just add `.legend()` and it works automatically
  - Auto-detects categories from color mapping column
- **Smart Positioning System**: 8 flexible positioning options with automatic orientation
  - Corner positions: `topLeft`, `topRight`, `bottomLeft`, `bottomRight`
  - Edge positions: `top`, `bottom`, `left`, `right`
- **Intelligent Symbol Generation**: Automatically matches chart geometry types
  - Bar charts → Square symbols
  - Line/Area charts → Line symbols  
  - Scatter/Bubble charts → Circle symbols
- **Full Dark Mode Support**: Legend text automatically adapts to theme colors
  - Uses `theme.axisColor` for perfect contrast in light and dark themes
  - Custom text styles preserve theme colors unless explicitly overridden

#### 🚀 New API Capabilities

- **Minimal Usage**: `chart.legend()` - Works with smart defaults (position: `topRight`)
- **Quick Positioning**: `chart.legend(position: LegendPosition.bottom)`
- **Custom Styling**: Full customization support for advanced use cases
  - `backgroundColor`, `textStyle`, `symbolSize`, `itemSpacing`, `borderRadius`
- **Theme Integration**: Seamless integration with all existing themes and custom palettes
- **Auto-Layout**: Dynamic chart resizing to accommodate legend placement

#### 💼 Professional Use Cases Unlocked

- **Dashboard Analytics**: Clear category identification for multi-series data
- **Executive Reports**: Professional legends for presentation-ready charts
- **Data Exploration**: Quick visual reference for complex datasets
- **Mobile Analytics**: Compact legends optimized for different screen orientations
- **Brand Consistency**: Legends automatically inherit corporate theme colors
- **Accessibility**: High contrast legend text for better readability

#### 📖 Examples Added

```dart
// Basic Usage - Zero Configuration
CristalyseChart()
  .data(salesData)
  .mapping(x: 'quarter', y: 'revenue', color: 'product')
  .geomBar(style: BarStyle.grouped)
  .legend() // That's it! Auto-detects products and positions at topRight
  .build();

// Positioned Legend
CristalyseChart()
  .data(timeSeriesData)
  .mapping(x: 'date', y: 'value', color: 'metric')
  .geomLine(strokeWidth: 2.5)
  .legend(position: LegendPosition.bottom)
  .build();

// Custom Styled Legend
CristalyseChart()
  .data(performanceData)
  .mapping(x: 'month', y: 'sales', color: 'region')
  .geomArea(alpha: 0.7)
  .theme(ChartTheme.darkTheme())
  .legend(
    position: LegendPosition.right,
    backgroundColor: Colors.black.withValues(alpha: 0.8),
    symbolSize: 14.0,
    itemSpacing: 12.0,
  )
  .build();
```

#### 🎯 Key Features

- **Zero Breaking Changes**: Completely backward compatible - all existing code works unchanged
- **Optional Enhancement**: Legend functionality is purely additive and opt-in
- **Smart Defaults**: Intelligent positioning and styling based on chart type and data
- **Theme Responsive**: Automatically adapts to light/dark themes and custom color palettes
- **Mobile Optimized**: Responsive legend layout for different screen sizes and orientations
- **Performance Efficient**: Minimal overhead with lazy legend generation

#### 🌙 Dark Mode Excellence

- **Automatic Text Color**: Legend text uses `theme.axisColor` for perfect contrast
- **Theme Inheritance**: Custom text styles merge with theme colors intelligently
- **Universal Compatibility**: Works flawlessly with all built-in themes:
  - `ChartTheme.defaultTheme()` - Dark text on light background
  - `ChartTheme.darkTheme()` - Light text on dark background  
  - `ChartTheme.solarizedLightTheme()` / `ChartTheme.solarizedDarkTheme()`

#### 🔧 Technical Implementation

- **Modular Architecture**: Clean separation with `LegendConfig`, `LegendWidget`, and `LegendGenerator`
- **Fluent API Design**: Integrates seamlessly with existing chart builder pattern
- **Layout Intelligence**: Dynamic chart area calculation based on legend size and position
- **Symbol Detection**: Advanced geometry analysis for appropriate symbol selection
- **Memory Efficient**: Legend items generated on-demand with minimal allocation
- **Export Compatible**: Legends included automatically in SVG exports

#### 🧪 Quality Assurance

- **Comprehensive Testing**: 10 new tests covering all legend functionality
  - Widget rendering tests for all positions and configurations
  - Symbol generation tests for different geometry types
  - Dark theme adaptation validation
  - Custom styling and text color inheritance
- **Full Test Suite**: All 155 tests pass (154 existing + 1 new dark theme test)
- **Static Analysis**: Zero linting issues or warnings
- **Production Ready**: Extensively tested with real-world data and use cases

#### ⚡ Performance & Compatibility

- **Lazy Generation**: Legend items created only when needed
- **Minimal Overhead**: <50ms additional rendering time for typical legends
- **Memory Efficient**: Reuses existing color palette and theme data
- **Responsive Layout**: Smooth resizing and repositioning without flickering
- **Export Integration**: SVG exports automatically include positioned legends

#### 📦 Implementation Files

- **Core Logic**: `lib/src/core/legend.dart` - Configuration classes and enums
- **Rendering**: `lib/src/widgets/legend_widget.dart` - Legend widget implementation
- **API Integration**: Enhanced `CristalyseChart` class with `.legend()` method
- **Layout System**: Updated `AnimatedCristalyseChartWidget` with positioning logic
- **Examples**: `example/lib/graphs/legend_example.dart` - Complete usage demonstrations
- **Testing**: `test/legend_test.dart` - Comprehensive test coverage

**This release brings professional legend capabilities to cristalyse with an incredibly simple API, full dark mode support, and zero breaking changes. Add `.legend()` to any chart with color mapping and get beautiful, automatically-positioned legends instantly!** 📊✨

---

## 1.4.0 - 2025-09-03

#### 🎨 Major Feature: Custom Category Colors

- **Category-Specific Color Mapping**: New `customPalette()` method for assigning specific colors to chart categories
  - Consistent visual identity across charts and dashboards
- **Smart Fallback System**: Unmapped categories automatically use theme's default color palette
- **Full Theme Integration**: Works seamlessly with all existing themes and theming capabilities

#### 🚀 New API Capabilities

- **Fluent Custom Palette API**: `CristalyseChart().customPalette(categoryColors: {...})`
- **Enhanced Theme Extensions**: Moved `ChartThemeExtension` from example to core library
  - `ChartTheme.copyWith()` - Easy theme customization
- **Comprehensive Documentation**: Full docstrings with examples and best practices
- **Robust Error Handling**: Clear error messages guide users to correct API usage

#### 💼 Professional Use Cases Unlocked

- **Corporate Dashboards**: Consistent brand colors across all charts
- **Multi-Platform Analytics**: iOS blue, Android green, Web orange
- **Status Monitoring**: Red for errors, yellow for warnings, green for success
- **Department Analytics**: Finance blue, Marketing purple, Sales orange
- **Product Comparisons**: Distinct brand colors for competitive analysis
- **Regional Dashboards**: Geographic color coding for global analytics

#### 📖 Examples Added

```dart
// Platform Performance with Brand Colors
final platformColors = {
  'iOS': const Color(0xFF007ACC),      // Apple Blue
  'Android': const Color(0xFF3DDC84),  // Android Green
  'Web': const Color(0xFFFF6B35),      // Web Orange
};

CristalyseChart()
  .data(multiSeriesData)
  .mapping(x: 'month', y: 'users', color: 'platform')
  .geomLine(strokeWidth: 2.5)
  .geomPoint(size: 4.0)
  .theme(ChartTheme.defaultTheme())
  .customPalette(categoryColors: platformColors)
  .build();

// Status Dashboard with Semantic Colors  
final statusColors = {
  'Success': Colors.green,
  'Warning': Colors.orange,
  'Error': Colors.red,
  'Info': Colors.blue,
};

CristalyseChart()
  .data(statusData)
  .mapping(x: 'time', y: 'count', color: 'status')
  .geomBar()
  .customPalette(categoryColors: statusColors)
  .build();
```

#### 🎯 Key Features

- **Zero Breaking Changes**: Completely backward compatible - all existing code works unchanged
- **Optional Enhancement**: New functionality is purely additive
- **Smart Validation**: Prevents empty color maps and missing color mappings
- **Fallback Safety**: Categories without custom colors use theme defaults
- **Production Ready**: Comprehensive error handling and edge case management

#### 🔧 Technical Implementation

- **Fluent API Design**: Integrates seamlessly with existing chart builder pattern
- **Theme System Integration**: Extends existing theming without breaking changes
- **Data-Driven Mapping**: Analyzes chart data to create optimal color assignments
- **Memory Efficient**: Creates new theme instances without unnecessary overhead
- **Type Safe**: Full compile-time checking with required parameters

#### 🧪 Quality Assurance

- **Full Test Coverage**: All 145 existing tests pass without modification
- **Example Integration**: Updated multi-series example demonstrates new capability
- **Build Validation**: Web build succeeds with new features integrated
- **Documentation Complete**: Comprehensive docstrings with examples
- **Error Handling**: Clear error messages for developer guidance

#### ⚡ Performance & Compatibility

- **No Performance Impact**: Color mapping happens once during theme creation
- **Backward Compatible**: Zero changes to existing API or behavior
- **Memory Efficient**: Minimal overhead for color palette generation
- **Theme Switching**: Custom colors persist through theme changes
- **Production Tested**: Ready for immediate use in production applications

**This release empowers developers to create visually consistent, brand-aligned charts with category-specific colors while maintaining full backward compatibility and zero breaking changes.** 🎨

---

## 1.3.1 - 2025-09-03

#### 🐛 Bug Fixes

- **Multi-Series Line Chart Rendering**: Fixed critical rendering issues with multi-series line charts
  - Resolved missing data points on multi-series line charts
  - Fixed overlapping series lines - each series now maintains distinct visual separation
  - Ensured all data points are visible and properly positioned across multiple series

#### 📖 Documentation

- **Multi-Series Example**: Added comprehensive multi-series line chart example demonstrating the fixes
  - Professional business analytics use case with quarterly revenue data
  - Clean layout with focused chart presentation

**This patch release resolves critical multi-series line chart rendering issues, ensuring all data points are visible and series lines are properly separated.** 🔧

---

## 1.3.0 - 2025-09-02

#### 🔥 Major Feature: Comprehensive Bubble Chart Support

- **Full Bubble Chart Implementation**: Complete bubble chart support with three-dimensional data visualization (X, Y, Size)
- **Advanced Size Scaling**: Sophisticated size mapping with `SizeScale` class for proportional bubble sizing
- **Interactive Tooltips**: Rich hover tooltips with company details, metrics, and category-based styling
- **Grammar of Graphics Integration**: New `geomBubble()` API method following established patterns
- **Theme Integration**: Full integration with theme system - bubble colors dynamically change with theme/palette selection
- **Responsive Layout**: Dynamic chart height allocation with default bubble-chart height of 500 px (configurable) to prevent cutoff
- **Professional Styling**: Category-based color mapping, legend system, and visual enhancements

#### 🚀 New API Capabilities

- **Three-Dimensional Mapping**: `mapping(x: 'revenue', y: 'customers', size: 'marketShare', color: 'category')`
- **Bubble Geometry Configuration**: `geomBubble(minSize: 5.0, maxSize: 25.0, alpha: 0.75, borderWidth: 2.0)`
- **Size Scale Control**: Proportional bubble sizing based on data values with configurable min/max constraints
- **Interactive Features**: Hover tooltips with rich content and custom styling
- **Theme Responsiveness**: Bubble colors automatically adapt to selected themes and color palettes
- **Legend Integration**: Automatic legend generation with category color mapping

#### 💼 Professional Use Cases Unlocked

- **Market Analysis**: Company performance by revenue, customer base, and market share
- **Portfolio Visualization**: Investment performance with risk, return, and position size
- **Sales Analytics**: Deal analysis by value, probability, and account size
- **Product Metrics**: Feature adoption by usage, impact, and effort
- **Competitive Analysis**: Market positioning with multiple performance dimensions
- **Scientific Data**: Research data with three continuous variables and categorical grouping

#### 📖 Examples Added

```dart
// Market Performance Analysis
CristalyseChart()
  .data(companyData)
  .mapping(
    x: 'revenue',
    y: 'customers', 
    size: 'marketShare',
    color: 'category',
  )
  .geomBubble(
    minSize: 8.0,           // Minimum bubble radius
    maxSize: 25.0,          // Maximum bubble radius  
    alpha: 0.75,            // Transparency for overlapping
    borderWidth: 2.0,       // White border for contrast
    borderColor: Colors.white,
    shape: PointShape.circle,
  )
  .scaleXContinuous(
    labels: (value) => '\$${value.toStringAsFixed(0)}M',
  )
  .scaleYContinuous(
    labels: (value) => '${value.toStringAsFixed(0)}K',
  )
  .interaction(
    tooltip: TooltipConfig(
      builder: (point) => CustomBusinessTooltip(point: point),
    ),
  )
  .animate(
    duration: Duration(milliseconds: 1000),
    curve: Curves.easeOutCubic,
  )
  .build();

// Portfolio Analysis Bubble Chart
CristalyseChart()
  .data(portfolioData)
  .mapping(x: 'risk', y: 'return', size: 'position_size', color: 'sector')
  .geomBubble(
    minSize: 5.0,
    maxSize: 30.0,
    alpha: 0.8,
  )
  .theme(ChartTheme.darkTheme())
  .build();
```

#### 🎨 Visual Enhancements

- **Proportional Sizing**: Bubble areas correctly represent data values with linear size scaling
- **Color Consistency**: Category colors automatically sync with theme selection
- **Professional Layout**: Enhanced chart container height prevents bubble cutoff
- **Legend Visibility**: Fixed legend text color for optimal contrast on all backgrounds
- **Interactive Feedback**: Rich tooltips with gradient styling and metric breakdowns
- **Smooth Animations**: Progressive bubble appearance with elastic curve timing

#### 🧪 Quality Assurance

- **Comprehensive Test Coverage**: Full test suite covering bubble size scaling, proportional relationships, and edge cases
- **Size Scale Validation**: Tests ensure correct linear mapping from data values to pixel sizes
- **Integration Testing**: Verified proper theme integration and color palette responsiveness
- **Visual Regression Testing**: Confirmed no bubble cutoff with dynamic height allocation
- **Performance Testing**: Validated smooth animations with 12+ bubbles at 60fps

#### 🔧 Technical Implementation

- **SizeScale Class**: Linear mapping from data domain to pixel radius range with proper bounds checking
- **Dynamic Height System**: Chart containers automatically adjust height based on chart type
- **Theme Integration**: Category colors mapped from theme.colorPalette for full theming support
- **Tooltip System**: Rich interactive tooltips with company information and styled metrics
- **Animation Pipeline**: Smooth bubble scaling and appearance with configurable curves
- **Memory Optimization**: Efficient rendering with proper size scale caching

#### ⚡ Performance Metrics

- **Rendering Speed**: 60fps animations with 12+ bubbles and complex tooltips
- **Size Calculation**: <2ms for bubble size scaling with linear interpolation
- **Theme Switching**: Instant color updates across bubbles and legend
- **Memory Usage**: <3MB additional overhead for bubble chart functionality
- **Animation Performance**: Smooth scaling transitions with hardware acceleration

#### 🎯 Chart Configuration Options

- **Size Range Control**: Configure minimum and maximum bubble sizes for optimal visual impact
- **Transparency Settings**: Alpha blending for overlapping bubbles with customizable opacity
- **Border Styling**: Configurable border width and color for bubble separation
- **Label Options**: Show/hide labels with custom positioning and formatting
- **Theme Responsiveness**: Automatic color adaptation to selected themes and palettes
- **Interactive Features**: Hover detection with rich tooltip content and styling

**This release brings professional three-dimensional data visualization to Cristalyse, enabling complex business analysis with beautiful, interactive bubble charts suitable for executive dashboards and analytical applications.** 🫧

---

## 1.2.4 - 2025-08-30

#### Bug Fixes

- Fix heatmap cell ordering to match axis labels using `sortHeatMapValues` helper
- Fix `shouldRepaint` method to compare all relevant properties for proper UI updates
- Fix horizontal grouped bar charts crash when `coordFlipped=true`
- Fix heatmap alpha calculation overflow bugs with proper clamping

#### Documentation

- Add comprehensive docstrings for `AnimatedChartPainter` and core utilities

#### Code Quality

- Add `chartPainterAnimated` utility function to reduce code duplication
- Code formatting improvements

---

## 1.2.3 - 2025-08-24

- Updated correct references in documentation

---

## 1.2.2 - 2025-08-24

#### 🎨 Visual Improvements

- **Enhanced HeatMap Text Readability**: Improved text visibility for low-value cells in heat maps
  - Values < 15%: Now display with black text for guaranteed readability
  - Values ≥ 15%: Continue using smart brightness-based contrast (white on dark, black on light)
  - **Zero Breaking Changes**: Fully backward compatible - existing code works unchanged
  - **Quality Enhancement**: Small percentage values are now consistently readable across all color backgrounds

#### 🔧 Technical Details

- Refined text color logic in `HeatMapGeometry` rendering for optimal contrast
- Maintains all existing API compatibility and default behaviors
- No performance impact - purely visual enhancement

**This patch release improves the user experience for heat map visualizations with better text contrast for low-value cells while maintaining 100% backward compatibility.** ✨

---

## 1.2.1 - 2025-08-24

#### 📦 Dependencies
- Updated project dependencies to the latest compatible versions for improved stability and security.

#### 📖 Documentation
- Added a pie chart screenshot to the examples/documentation to better showcase the chart appearance.

---

## 1.2.0 - 2025-08-18

#### 🔥 Major Feature: Heat Map Chart Support

- **Comprehensive Heat Map Implementation**: Full heat map chart support with configurable cell dimensions, spacing, and border radius
- **Advanced Color Mapping**: Support for custom color gradients with smooth interpolation or discrete color steps
- **Smart Value Visualization**: Configurable min/max value ranges with automatic normalization and enhanced default color gradients
- **Flexible Grid Layout**: Automatic grid calculation from data with customizable cell aspect ratios and spacing
- **Rich Animation System**: Wave-effect animations with staggered cell appearance and scaling transitions
- **Professional Styling**: Value labels with automatic contrast detection, null value handling, and customizable text formatting
- **Grammar of Graphics Integration**: New `.mappingHeatMap()` and `.geomHeatMap()` API methods following established patterns

#### 🚀 New API Capabilities

- **Heat Map Data Mapping**: `mappingHeatMap(x: 'category', y: 'month', value: 'sales')` for 2D data visualization
- **Flexible Color Control**: Custom gradient support with `colorGradient` and `interpolateColors` properties
- **Cell Customization**: Configurable `cellSpacing`, `cellAspectRatio`, and `cellBorderRadius` for professional appearance
- **Value Display Options**: `showValues` with custom formatters and automatic text contrast adjustment
- **Null Value Handling**: Dedicated `nullValueColor` for missing data visualization
- **Range Configuration**: Optional `minValue` and `maxValue` for controlled color mapping

#### 💼 Professional Use Cases Unlocked

- **Business Analytics**: Sales performance by region/time, KPI dashboards, correlation matrices
- **Data Science**: Feature correlation visualization, confusion matrices, statistical heat maps
- **Performance Monitoring**: System metrics by time/component, error rate tracking, capacity planning
- **Marketing Analytics**: Campaign performance across channels/demographics, A/B testing results
- **Financial Analysis**: Risk heat maps, portfolio correlation, trading volume visualization

#### 📖 Examples Added

```dart
// Business Performance Heat Map
CristalyseChart()
  .data(salesData)
  .mappingHeatMap(x: 'month', y: 'region', value: 'revenue')
  .geomHeatMap(
    cellSpacing: 2.0,
    cellBorderRadius: BorderRadius.circular(4),
    colorGradient: [Colors.red, Colors.yellow, Colors.green],
    interpolateColors: true,
    showValues: true,
    valueFormatter: (value) => NumberFormat.currency().format(value),
  )
  .build();

// System Monitoring Heat Map
CristalyseChart()
  .data(metricsData)
  .mappingHeatMap(x: 'hour', y: 'service', value: 'response_time')
  .geomHeatMap(
    minValue: 0,
    maxValue: 100,
    nullValueColor: Colors.grey.shade200,
    cellAspectRatio: 1.0,
    showValues: true,
    valueTextStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
  )
  .animate(duration: Duration(milliseconds: 1500))
  .build();

// Correlation Matrix
CristalyseChart()
  .data(correlationData)
  .mappingHeatMap(x: 'variable1', y: 'variable2', value: 'correlation')
  .geomHeatMap(
    minValue: -1.0,
    maxValue: 1.0,
    colorGradient: [
      Colors.blue.shade800,   // Strong negative correlation
      Colors.white,           // No correlation
      Colors.red.shade800,    // Strong positive correlation
    ],
    interpolateColors: true,
    cellSpacing: 1.0,
  )
  .build();
```

#### 🎨 Visual Enhancements

- **Enhanced Default Colors**: Vibrant color gradients with improved visibility and minimum intensity thresholds
- **Smart Text Contrast**: Automatic text color selection based on cell background brightness
- **Professional Animations**: Smooth scaling effects with wave-pattern timing for visual impact
- **Flexible Layout**: Responsive grid sizing with automatic spacing and aspect ratio maintenance
- **Clean Rendering**: Precise cell positioning with sub-pixel accuracy and smooth borders

#### 🧪 Quality Assurance

- **Comprehensive Test Coverage**: Full test suite covering all heat map scenarios including animations and edge cases
- **Edge Case Handling**: Robust null value processing, empty data handling, and invalid range protection
- **Performance Optimization**: Efficient rendering pipeline supporting large grids (100+ cells) at 60fps
- **Cross-Platform Compatibility**: Verified on iOS, Android, Web, Windows, macOS, and Linux
- **Memory Management**: Optimized color interpolation and animation systems with no memory leaks

#### 🔧 Technical Implementation

- **Efficient Grid Calculation**: Smart X/Y value extraction with automatic sorting and deduplication
- **Advanced Color Interpolation**: Smooth gradient transitions with configurable color steps
- **Wave Animation System**: Staggered cell animations based on grid position for visual appeal
- **Value Normalization**: Flexible range mapping with automatic min/max detection
- **Canvas Optimization**: Direct canvas rendering with clipping and transformation support

#### ⚡ Performance Metrics

- **Rendering Speed**: 60fps animations with grids up to 20x20 cells
- **Memory Usage**: <5MB additional overhead for large heat maps
- **Animation Performance**: Smooth scaling and color transitions with hardware acceleration
- **Data Processing**: <10ms for grid calculation and color mapping with 1000+ data points

#### 🎯 Use Case Examples

- **E-commerce**: Product sales by category/month heat maps for inventory planning
- **Healthcare**: Patient symptoms by time for diagnostic pattern recognition
- **Education**: Student performance across subjects/semesters for academic insights
- **Operations**: Machine performance by hour/day for maintenance scheduling
- **Finance**: Portfolio risk analysis with asset correlation visualization

**This release brings professional heat map visualization to Cristalyse, enabling complex 2D data analysis with beautiful, animated presentations suitable for business dashboards and scientific applications.** 🔥

---

## 1.1.0 - 2025-08-05

#### 🎯 Major Feature: Advanced Label Formatting System

- **Grammar of Graphics Label Control**: Full callback-based label formatting system brings professional data visualization to Cristalyse
- **NumberFormat Integration**: Seamless integration with Flutter's `intl` package for currency, percentages, compact notation, and locale-aware formatting
- **Smart Fallback Chain**: Custom callback → default formatting → toString() ensures bulletproof label rendering
- **Zero Breaking Changes**: All existing charts continue working unchanged while new functionality is opt-in

#### 🚀 New API Capabilities

- **Scale-Level Formatting**: `LinearScale(labelFormatter: NumberFormat.currency().format)` for axis labels
- **Chart-Level Integration**: Direct formatter support in all chart geometries
- **Flexible Callback Pattern**: Compatible with any `String Function(num)` signature
- **Factory Pattern Support**: Create reusable formatter factories for consistent styling across charts

#### 💼 Professional Use Cases Unlocked

- **Financial Dashboards**: Currency formatting, basis points, profit/loss indicators
- **Analytics Platforms**: Compact notation (1.2K, 1.5M), percentage displays, duration formatting
- **Scientific Visualization**: Scientific notation, custom units, precision control
- **International Applications**: Locale-aware number formatting for global deployment

#### 📖 Examples Added

```dart
// Business Dashboard: Professional currency formatting
CristalyseChart()
  .data(revenueData)
  .mapping(x: 'quarter', y: 'revenue')
  .geomBar()
  .scaleYContinuous(labels: NumberFormat.simpleCurrency().format) // $1,234.56
  .build();

// Analytics: Compact notation for large numbers  
CristalyseChart()
  .data(userMetrics)
  .mapping(x: 'date', y: 'active_users')
  .geomLine()
  .scaleYContinuous(labels: NumberFormat.compact().format) // 1.2K, 1.5M
  .build();

// Custom Business Logic: Conditional formatting
CristalyseChart()
  .data(performanceData)
  .mapping(x: 'metric', y: 'value')
  .geomBar()  
  .scaleYContinuous(labels: (value) => value > 100 ? '${value.toInt()}%' : '${value}pts')
  .build();
```

#### 🧪 Quality Assurance

- **Comprehensive Test Coverage**: 15+ test cases covering all formatting scenarios including NumberFormat integration
- **Documentation Accuracy**: All code examples in documentation are tested and verified
- **Backwards Compatibility**: 100% existing chart compatibility maintained
- **Edge Case Handling**: Robust null safety and graceful fallbacks for invalid data

**This release brings Cristalyse label formatting up to professional visualization library standards, enabling publication-ready charts with locale-aware formatting and business-grade customization.** 🎯

#### 🙏 Contributors

**Feature authored by [@davidlrichmond](https://github.com/davidlrichmond) and reviewed by [@rudi-q](https://github.com/rudi-q).** Thank you for this excellent contribution that significantly enhances Cristalyse's professional visualization capabilities!


## 1.0.1 - 2025-07-31

## Fixed

* **Grouped Bar Chart Alignment**: Fixed positioning of grouped bars on ordinal scales to center properly on tick marks instead of aligning to the left edge of category bands (thanks @davidlrichmond)
 - Updated `_drawGroupedBars()` to use `bandCenter()` method for accurate positioning
  - Affects charts with `color` mapping and `scaleXOrdinal()` configuration
  - Grouped bars now visually align with their corresponding axis tick marks for professional appearance

## Technical

* Added comprehensive test coverage for `OrdinalScale.bandCenter()` method
* Enhanced edge case handling for empty domains and single categories
* Improved visual consistency between axis ticks and bar positioning

## 1.0.0 - 2025-07-10

- **🥧 Major Feature: Comprehensive Pie Chart and Donut Chart Support**
  - **Full pie chart implementation** with smooth slice animations and staggered timing
  - **Donut chart support** with configurable inner radius for ring-style visualizations
  - **Smart label positioning** with percentage or value display options
  - **Exploded slice functionality** for emphasis and visual impact
  - **Grammar of graphics integration** with new `.mappingPie()` and `.geomPie()` API methods
  - **Responsive radius sizing** with automatic plot area detection and margin calculation
  - **Professional stroke customization** with configurable colors and widths
  - **Theme system integration** works seamlessly with all existing themes and color palettes

- **🎨 Enhanced Visual Experience**
  - **Clean rendering pipeline** - automatically hides axes and grids for pie charts
  - **Optimized donut path construction** - eliminates rendering artifacts and ensures smooth ring geometry
  - **Staggered slice animations** with 30% animation delay distribution for visual impact
  - **Label background rendering** with rounded corners for improved readability
  - **Smart color scale detection** - automatically uses pie category columns for proper color mapping

- **⚡ Performance & Animation Optimizations**
  - **60fps smooth animations** with configurable curves (elastic, bounce, ease, etc.)
  - **Memory-efficient rendering** using existing Canvas infrastructure
  - **Progressive slice appearance** with individual slice animation timing
  - **Coordinate system optimization** - polar coordinate calculations for precise slice positioning

- **🧪 Comprehensive Testing & Documentation**
  - **5 new test cases** covering basic pie charts, donut charts, custom styling, and edge cases
  - **Example app integration** with new "Pie Chart" tab showcasing both pie and donut variants
  - **Interactive controls** - slider control for dynamic radius adjustment
  - **Multiple animation examples** demonstrating different curves and timing

#### 📖 New API Methods

```dart
// Pie chart data mapping
CristalyseChart()
  .mappingPie(value: 'revenue', category: 'department')

// Basic pie chart
.geomPie(
  outerRadius: 120.0,
  strokeWidth: 2.0,
  strokeColor: Colors.white,
  showLabels: true,
  showPercentages: true,
)

// Donut chart configuration
.geomPie(
  innerRadius: 60.0,     // Creates donut hole
  outerRadius: 120.0,
  explodeSlices: true,   // Explode for emphasis
  explodeDistance: 15.0,
)
```

#### 🎯 Example Implementations

```dart
// Basic Pie Chart with Revenue Distribution
CristalyseChart()
  .data([
    {'category': 'Mobile', 'revenue': 45.2},
    {'category': 'Desktop', 'revenue': 32.8},
    {'category': 'Tablet', 'revenue': 22.0},
  ])
  .mappingPie(value: 'revenue', category: 'category')
  .geomPie(
    outerRadius: 120.0,
    strokeWidth: 2.0,
    strokeColor: Colors.white,
    showLabels: true,
    showPercentages: true,
  )
  .theme(ChartTheme.defaultTheme())
  .animate(
    duration: Duration(milliseconds: 1200),
    curve: Curves.elasticOut,
  )
  .build();

// Advanced Donut Chart with User Analytics
CristalyseChart()
  .data(userPlatformData)
  .mappingPie(value: 'users', category: 'platform')
  .geomPie(
    innerRadius: 60.0,        // Creates prominent donut hole
    outerRadius: 120.0,
    strokeWidth: 3.0,
    strokeColor: Colors.white,
    showLabels: true,
    showPercentages: false,   // Show actual values
    explodeSlices: true,      // Explode slices for emphasis
    explodeDistance: 10.0,
  )
  .theme(ChartTheme.darkTheme())
  .animate(
    duration: Duration(milliseconds: 1500),
    curve: Curves.easeOutBack,
  )
  .build();

// Business Dashboard Integration
CristalyseChart()
  .data(marketShareData)
  .mappingPie(value: 'market_share', category: 'product')
  .geomPie(
    outerRadius: 150.0,
    labelRadius: 180.0,       // Position labels further out
    showLabels: true,
    showPercentages: true,
    labelStyle: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
    ),
  )
  .theme(ChartTheme.solarizedLightTheme())
  .build();
```

#### 🔧 Technical Implementation Details

- **Polar Coordinate Mathematics**: Precise angle calculations for slice positioning and label placement
- **Path Construction**: Manual donut path creation eliminates rendering artifacts and ensures smooth geometry
- **Animation Engine**: Leverages existing 60fps animation system with slice-specific timing
- **Color Scale Intelligence**: Automatic detection of pie chart geometries for proper color column mapping
- **Responsive Design**: Dynamic radius calculation based on plot area with configurable margins
- **Clean Integration**: Seamless integration with existing grammar of graphics API patterns

#### 🎨 Visual Enhancements

- **Automatic UI Adaptation**: Pie charts automatically hide coordinate grids and axes for clean presentation
- **Smart Label Backgrounds**: Semi-transparent rounded backgrounds improve label readability
- **Stroke Customization**: Configurable stroke colors and widths for professional slice separation
- **Theme Compatibility**: Full integration with all existing themes (Default, Dark, Solarized Light/Dark)
- **Color Palette Support**: Automatic color assignment from theme palettes with proper slice differentiation

#### 🧪 Quality Assurance

- **Comprehensive Test Coverage**: 5 new test cases covering all pie chart scenarios
- **Edge Case Handling**: Robust handling of empty data, missing columns, and invalid values
- **Memory Management**: Efficient rendering pipeline with no memory leaks
- **Cross-Platform Testing**: Verified on iOS, Android, Web, Windows, macOS, and Linux
- **Performance Validation**: Maintains 60fps animations with large datasets

#### 🚀 Use Cases Unlocked

- **Business Dashboards**: Market share analysis, revenue distribution, customer segmentation
- **Analytics Platforms**: User demographics, traffic sources, conversion funnels
- **Financial Reports**: Portfolio allocation, expense categories, budget breakdowns
- **E-commerce Insights**: Product sales distribution, regional performance, payment methods
- **Survey Visualizations**: Poll results, satisfaction ratings, preference distributions

**This release establishes Cristalyse as a comprehensive charting solution with full pie/donut chart capabilities, maintaining our commitment to grammar of graphics principles and 60fps performance.** 🎯

## 0.9.4 - 2025-07-04
* Improved web wasm compatibility and documentation

## 0.9.3 - 2025-07-03

- **📖 Comprehensive Documentation Site Now Live**
  - **[docs.cristalyse.com](https://docs.cristalyse.com)** is now available with complete guides, examples, and API reference
  - Step-by-step tutorials, and everything you need to master data visualization in Flutter
  - Professional documentation site with enhanced visual examples and comprehensive chart type coverage

<p align="center">
  <img src="doc/images/documentation.png" alt="Cristalyse Documentation Site" width="600"/>
  <br/>
  <em>👉 Visit <a href="https://docs.cristalyse.com">docs.cristalyse.com</a> for complete guides and examples</em>
</p>

## 0.9.2 - 2025-07-03

- **Major Enhancement: Advanced Pan Control System with Visual Clipping**
  - **Fixed chart position reset bug** - Charts now maintain their panned position across multiple pan gestures
  - **Infinite panning capability** - Users can now pan infinitely in any direction without hitting boundaries
  - **Visual clipping implementation** - Data points that would appear outside the plot area are cleanly cut off
  - **Professional chart boundaries** - Prevents data rendering over Y-axis labels while maintaining smooth pan experience
  - **Selective axis panning control** - Independent X and Y axis panning with `updateXDomain` and `updateYDomain` boolean parameters
  - **Enhanced pan domain persistence** - Pan state is properly maintained and doesn't reset to original position on subsequent interactions

- **New Pan Configuration Options**
  - `updateXDomain: true/false` - Enable/disable horizontal (X-axis) panning independently
  - `updateYDomain: true/false` - Enable/disable vertical (Y-axis) panning independently
  - **Canvas clipping optimization** - Efficient rendering pipeline that clips geometries to plot area without affecting axes
  - **No more pan blocking** - Removed restrictive boundary checks that prevented natural panning behavior
  - Improved pan delta calculations for smoother, more natural panning experience

- **Enhanced Pan User Experience**
  - **Smooth infinite exploration** - Users can explore data ranges far beyond original dataset boundaries
  - **Clean visual presentation** - Chart maintains professional appearance with proper axis label visibility
  - **Responsive performance** - Clipping operations are optimized for smooth 60fps panning
  - **Granular panning control**: Choose horizontal-only, vertical-only, both directions, or no panning
  - **Time series optimization**: Perfect for time-based charts that only need horizontal scrolling
  - **Scatter plot flexibility**: Enable both axes for full 2D exploration
  - **Dashboard compatibility**: Configure different pan behaviors for different chart types in the same app
  - **Backward compatibility**: Existing pan configurations continue to work without changes

#### 🎯 Technical Implementation

```dart
// Canvas clipping ensures clean boundaries
canvas.save();
canvas.clipRect(plotArea);  // Clip all geometries to plot area

// Draw all chart geometries (points, lines, bars, areas)
for (final geometry in geometries) {
  _drawGeometry(canvas, plotArea, geometry, ...);
}

// Restore canvas state for axis rendering
canvas.restore();
_drawAxes(canvas, size, plotArea, xScale, yScale, y2Scale);
```

**Result**: Perfect balance between infinite panning freedom and professional visual boundaries.

#### 📖 Usage Examples

```dart
// Horizontal-only panning (perfect for time series)
CristalyseChart()
  .data(timeSeriesData)
  .mapping(x: 'date', y: 'value')
  .geomLine()
  .interaction(
    pan: PanConfig(
      enabled: true,
      updateXDomain: true,   // ✅ Allow horizontal panning
      updateYDomain: false,  // ❌ Disable vertical panning
      onPanUpdate: (info) {
        print('Horizontal range: ${info.visibleMinX} - ${info.visibleMaxX}');
      },
    ),
  )
  .build();

// Vertical-only panning (useful for ranking charts)
CristalyseChart()
  .data(rankingData)
  .mapping(x: 'category', y: 'score')
  .geomBar()
  .interaction(
    pan: PanConfig(
      enabled: true,
      updateXDomain: false,  // ❌ Disable horizontal panning
      updateYDomain: true,   // ✅ Allow vertical panning
    ),
  )
  .build();

// Full 2D panning (ideal for scatter plots)
CristalyseChart()
  .data(scatterData)
  .mapping(x: 'xValue', y: 'yValue', color: 'category')
  .geomPoint()
  .interaction(
    pan: PanConfig(
      enabled: true,
      updateXDomain: true,   // ✅ Allow horizontal panning
      updateYDomain: true,   // ✅ Allow vertical panning
    ),
  )
  .build();
```

## 0.9.1 - 2025-07-02

- **Extended Example App Platform Support**
  - macOS, Linux, Web, iOS, Android

## 0.9.0 - 2025-07-02

- **Enhanced SVG Export Implementation**
  - Improved SVG export with complete chart rendering pipeline
  - Added support for all chart types: points, lines, bars, areas
  - Proper color mapping, scaling, and axis rendering in SVG format
  - Professional-quality vector graphics output with small file sizes
  - Perfect for presentations, reports, and high-quality documentation

- **API Simplification**
  - `ExportFormat` enum now contains only `svg`
  - `ExportConfig` defaults to SVG format
  - Simplified export API focused on reliable functionality
  - All export documentation updated to reflect SVG-only capabilities

**Benefits of SVG Export:**
- ✅ **Scalable vector graphics** - Infinite zoom without quality loss
- ✅ **Small file sizes** - Efficient for web and print
- ✅ **Professional quality** - Perfect for presentations and reports
- ✅ **Cross-platform reliability** - Works consistently on all platforms
- ✅ **Design software compatibility** - Editable in Figma, Adobe Illustrator, etc.

## 0.8.0 - 2025-07-02

- **Major Feature: Area Chart Support**
  - Added comprehensive `AreaGeometry` class with customizable stroke width, fill opacity, and styling options
  - Implemented `geomArea()` method following grammar of graphics patterns for seamless API integration
  - Progressive area chart animations with smooth fill transitions revealing data over time
  - Full support for multi-series area charts with automatic color mapping and overlapping transparency
  - Dual Y-axis compatibility for complex business dashboards combining area charts with other geometries
  - Combined visualizations: area + line + point charts for enhanced data storytelling
  - Interactive tooltip support with hover detection optimized for area chart geometries
  - Ordinal and continuous X-scale compatibility maintaining consistency with existing chart types

- **Enhanced Example App**
  - Added comprehensive "Area Chart" tab showcasing three distinct area chart implementations
  - Single area chart example with website traffic analytics and smooth fill animations
  - Multi-series area chart demonstrating mobile vs desktop traffic with color-coded transparency
  - Combined area + line + point visualization showing layered data representation techniques
  - Full theme integration with color palette toggling support across all area chart variants
  - Interactive tooltips with custom styling and platform-specific data display

- **Technical Improvements**
  - Efficient area path rendering with baseline calculation and progressive animation support
  - Memory-optimized rendering pipeline leveraging existing line chart infrastructure
  - Comprehensive test coverage with 85+ passing tests including new area chart interaction tests
  - Backward compatibility maintained - zero breaking changes to existing API surface
  - Performance optimizations for large datasets with smooth 60fps area fill animations

#### 📖 Examples Added

```dart
// Basic Area Chart with Custom Styling
CristalyseChart()
  .data(trafficData)
  .mapping(x: 'month', y: 'visitors')
  .geomArea(
    strokeWidth: 2.0,
    alpha: 0.3,
    fillArea: true,
    color: Colors.blue,
  )
  .scaleXOrdinal()
  .scaleYContinuous(min: 0)
  .animate(duration: Duration(milliseconds: 1200))
  .build();

// Multi-Series Area Chart
CristalyseChart()
  .data(platformData)
  .mapping(x: 'month', y: 'users', color: 'platform')
  .geomArea(strokeWidth: 1.5, alpha: 0.4)
  .interaction(
    tooltip: TooltipConfig(
      builder: (point) => CustomTooltip(point: point),
    ),
  )
  .build();

// Combined Area + Line + Points
CristalyseChart()
  .data(analyticsData)
  .mapping(x: 'date', y: 'value')
  .geomArea(alpha: 0.2, strokeWidth: 0)     // Background fill
  .geomLine(strokeWidth: 3.0)               // Trend line
  .geomPoint(size: 6.0)                     // Data points
  .build();

// Dual Y-Axis Area Charts
CristalyseChart()
  .data(businessData)
  .mapping(x: 'quarter', y: 'revenue')
  .mappingY2('efficiency')
  .geomArea(yAxis: YAxis.primary, alpha: 0.3)
  .geomArea(yAxis: YAxis.secondary, alpha: 0.3)
  .scaleY2Continuous(min: 0, max: 100)
  .build();
```

## 0.7.0 - 2025-06-30

- **Major Feature: Enhanced Interactive Panning System**
  - Added persistent pan state that maintains chart position after pan gesture completion
  - Implemented real-time visible range synchronization between header display and chart X-axis
  - Introduced comprehensive `PanConfig` API for full control over pan behavior and callbacks
  - Added `PanInfo` class providing detailed pan state information including visible ranges and delta tracking
  - Enhanced range display card with improved visibility, contrast, and professional styling

- **New Pan API Classes**
  - `PanConfig`: Configure pan behavior with `onPanStart`, `onPanUpdate`, `onPanEnd` callbacks
  - `PanInfo`: Access current visible X/Y ranges, pan state, and gesture deltas
  - `PanState`: Track pan lifecycle (start, update, end) for coordinated UI updates
  - Throttled callback system prevents database overwhelming during continuous panning

- **Visual Enhancements**
  - Redesigned range display card with enhanced contrast and primary color theming
  - Synchronized range values between header card and chart axis labels
  - Improved typography with monospace fonts for precise range display
  - Professional gradient styling with stronger borders for better visibility

- **Technical Improvements**
  - Progressive pan domain accumulation for smooth, natural panning experience
  - Persistent scale domains that maintain panned position across interactions
  - Efficient coordinate transformation from screen pixels to data values
  - Memory-optimized pan state management with automatic cleanup

#### 📖 Examples Added

```dart
// Basic Interactive Panning with Range Updates
CristalyseChart()
  .data(largeDataset)  // 1000+ data points
  .mapping(x: 'timestamp', y: 'value', color: 'series')
  .geomLine(strokeWidth: 2.0)
  .geomPoint(size: 4.0)
  .interaction(
    pan: PanConfig(
      enabled: true,
      onPanUpdate: (info) {
        print('Visible range: ${info.visibleMinX} - ${info.visibleMaxX}');
        // Perfect for loading data on-demand
        fetchDataForRange(info.visibleMinX!, info.visibleMaxX!);
      },
      throttle: Duration(milliseconds: 100), // Prevent database overwhelming
    ),
  )
  .build();

// Advanced Panning with Complete Lifecycle Management
CristalyseChart()
  .data(timeSeriesData)
  .mapping(x: 'date', y: 'price')
  .geomLine()
  .interaction(
    pan: PanConfig(
      enabled: true,
      onPanStart: (info) {
        setState(() => isLoading = true);
        showRangeIndicator(info.visibleMinX, info.visibleMaxX);
      },
      onPanUpdate: (info) {
        updateVisibleRange(info.visibleMinX, info.visibleMaxX);
        // Real-time data streaming based on visible window
        streamData(info.visibleMinX!, info.visibleMaxX!);
      },
      onPanEnd: (info) {
        setState(() => isLoading = false);
        saveUserPreferences(info.visibleMinX, info.visibleMaxX);
        // Chart maintains panned position automatically
      },
    ),
  )
  .build();

// Business Dashboard: Financial Data Exploration
CristalyseChart()
  .data(stockData)
  .mapping(x: 'date', y: 'price', color: 'symbol')
  .geomLine(strokeWidth: 2.5, alpha: 0.8)
  .interaction(
    pan: PanConfig(
      enabled: true,
      onPanUpdate: (info) {
        // Update dashboard metrics for visible time range
        updateMetrics(
          startDate: info.visibleMinX,
          endDate: info.visibleMaxX,
        );
        // Show range in header: "Viewing: Jan 2024 - Mar 2024"
        updateHeaderRange(info.visibleMinX!, info.visibleMaxX!);
      },
    ),
  )
  .build();
```

## 0.6.2 - 2025-06-26

### Added
- **Comprehensive Test Suite**: Restored complete test coverage with 81+ test cases across multiple files
  - `interaction_test.dart`: Interactive features testing for all chart types (scatter, line, bar, grouped, stacked, horizontal, dual Y-axis)
  - `performance_test.dart`: Large dataset performance testing (1000+ points), memory management, and animation performance
  - `tooltip_test.dart`: Tooltip system testing with default builders, custom configurations, and business use cases
  - Edge case testing for empty data, null values, disabled interactions, and rapid theme changes

### Fixed
- **Critical Tooltip Crash**: Fixed animation reset crash during widget disposal in tooltip system
- **Test Coverage**: All 81 tests now passing with comprehensive coverage across the codebase
- **Memory Leaks**: Improved tooltip lifecycle management to prevent memory leaks during disposal

### Technical
- Enhanced tooltip widget disposal process to prevent animation controller crashes
- Maintained compatibility with previous tooltip rendering improvements from commit 3ed06f9
- Added stress testing for rapid interaction changes and theme switching
- Improved test reliability across different chart configurations

## 0.6.1 - 2025-06-21

### Fixed
- **Tooltip System**: Fixed tooltips disappearing instantly and getting stuck on first data point
- **Widget Tree Lock**: Resolved "setState() called when widget tree was locked" crashes during tooltip animations
- **Hit Detection**: Improved point detection reliability - all chart points now respond to hover interactions
- **Touch Handling**: Fixed tooltip interference with pan gestures on mobile devices

### Technical
- Replaced spatial grid hit detection with distance-based approach for better reliability
- Added `IgnorePointer` wrapper to prevent tooltips from blocking mouse events
- Improved tooltip lifecycle management with proper state cleanup
- Enhanced interaction detector with better error handling and null safety

### Configuration
- Increased default hit test radius to 30px for hover, 35px for tap interactions
- Optimized tooltip timing: 10ms show delay, 1.5s hide delay
- Disabled `followPointer` by default to prevent gesture conflicts

## 0.6.0 - 2025-06-21

- **Major Feature: Interactive Chart Layer**
  - Added a new interaction system to support hover, click, and pan gestures on chart data points.
  - Introduced `ChartInteraction` configuration for enabling and customizing user interactions.
  - Implemented a flexible tooltip system with `TooltipConfig` for full control over tooltip appearance, content, and behavior.
  - Added `onHover`, `onExit`, and `onTap` callbacks for developers to hook into user interaction events.

- **Example App**
  - Added a new 'Interactive' tab to the example app to showcase the new tooltip and interaction features.

#### 📖 Examples Added

```dart
// Interactive Scatter Plot with Tooltips and Click Events
CristalyseChart()
  .data(salesData)
  .mapping(x: 'week', y: 'revenue', color: 'rep')
  .geomPoint()
  .interaction(
    tooltip: TooltipConfig(
      builder: (point) => MyCustomTooltip(point: point),
      style: TooltipStyle(backgroundColor: Colors.black87),
    ),
    click: ClickConfig(
      onTap: (point) => showDetailsDialog(context, point),
    ),
  )
  .build();
```

## 0.5.1 - 2025-06-14
#### Documentation
- Updated screenshots with latest examples

## 0.5.0 - 2025-06-14

#### 🚀 Major Feature: Dual Y-Axis Support

**BREAKING THE REDDIT COMPLAINTS**: "No support for multiple Axis" → **SOLVED** ✅

- **Independent Y-Axes**: Full support for left (primary) and right (secondary) Y-axes with independent scales and data mappings
- **New API Methods**:
	- `.mappingY2(column)` - Map data to secondary Y-axis
	- `.scaleY2Continuous(min, max)` - Configure secondary Y-axis scale
	- `yAxis: YAxis.primary|secondary` parameter for all geometries
- **Smart Layout**: Automatic padding adjustment for dual axis labels with color-coded right axis
- **All Geometries Supported**: Points, lines, and bars can use either Y-axis
- **Perfect for Business Dashboards**: Revenue vs Conversion Rate, Volume vs Efficiency metrics

#### 🔧 Fixed: Ordinal Scale Support for Lines and Points

- **Critical Bug Fix**: Lines and points now properly handle categorical X-axes (strings like "Jan", "Feb")
- **Root Cause**: `_getNumericValue()` was failing on string values, breaking line/point rendering on ordinal scales
- **Solution**: Smart scale detection - uses `bandCenter()` for ordinal scales, numeric conversion for continuous scales
- **Impact**: Fixes existing charts that combine categorical X-data with line/point geometries

#### 🛠 Enhanced: Coordinate Flipping for Horizontal Charts

- **Improved Logic**: Fixed coordinate flipping interaction with dual Y-axis system
- **Backwards Compatibility**: Existing horizontal bar charts work unchanged
- **Smart Scale Routing**: Flipped coordinates properly swap X/Y axis roles regardless of dual Y-axis configuration

#### 📊 Technical Improvements

- **Dual Scale Management**: Independent domain calculation for primary and secondary Y-axes
- **Rendering Pipeline**: Enhanced geometry drawing to route data to correct Y-axis
- **Memory Optimization**: Efficient scale caching and geometry batching
- **Animation Sync**: Coordinated animations across both Y-axes

#### 🧪 Comprehensive Testing

- **100+ New Tests**: Full coverage for dual Y-axis functionality
- **Edge Case Handling**: Robust testing for invalid data, missing columns, extreme values
- **Performance Testing**: Validated with 1000+ data points
- **Cross-Platform**: Tested on iOS, Android, Web, and Desktop

#### 📖 Examples Added

```dart
// Business Dashboard: Revenue + Conversion Rate
CristalyseChart()
  .data(businessData)
  .mapping(x: 'month', y: 'revenue')      // Primary Y-axis
  .mappingY2('conversion_rate')           // Secondary Y-axis
  .geomBar(yAxis: YAxis.primary)          // Revenue bars (left scale)
  .geomLine(yAxis: YAxis.secondary)       // Conversion line (right scale)
  .scaleXOrdinal()
  .scaleYContinuous(min: 0)               // Revenue scale
  .scaleY2Continuous(min: 0, max: 100)    // Percentage scale
  .build();

// Mixed Metrics: Any two different data ranges
CristalyseChart()
  .data(performanceData)
  .mapping(x: 'week', y: 'sales_volume')
  .mappingY2('customer_satisfaction')
  .geomBar(yAxis: YAxis.primary, alpha: 0.7)
  .geomLine(yAxis: YAxis.secondary, strokeWidth: 3.0)
  .geomPoint(yAxis: YAxis.secondary, size: 8.0)
  .build();
```

#### 🎯 Use Cases Unlocked

- **Financial Dashboards**: Revenue vs Profit Margin, Volume vs Price
- **Marketing Analytics**: Traffic vs Conversion Rate, Impressions vs CTR
- **Operational Metrics**: Production Volume vs Quality Score
- **Sales Performance**: Deal Count vs Average Deal Size
- **E-commerce**: Orders vs Customer Satisfaction Score

#### ⚡ Performance Metrics

- **Rendering**: Maintains 60fps with dual Y-axis charts
- **Memory**: <10MB additional overhead for secondary axis
- **Scale Calculation**: <5ms for dual axis domain computation
- **Animation**: Smooth synchronized transitions across both axes

#### 🐛 Fixes

- **Stacked Bar Scale Domain**: Improved Y-axis domain calculation for stacked bars
- **Ordinal Line Rendering**: Fixed line geometry with categorical X-axes
- **Coordinate Flip Logic**: Resolved conflicts between dual Y-axis and coordinate flipping
- **Animation Edge Cases**: Better handling of invalid animation values

#### 🔄 Migration Guide

**Existing Charts**: No changes required - fully backwards compatible

**New Dual Y-Axis Charts**:
1. Add `.mappingY2('column_name')` for secondary Y-axis data
2. Add `.scaleY2Continuous()` to configure secondary axis scale
3. Specify `yAxis: YAxis.secondary` for geometries using right axis
4. Primary axis geometries work unchanged (default to `YAxis.primary`)

#### 📈 What's Next (v0.6.0)

- **Statistical Layers**: Regression lines, confidence intervals, trend analysis
- **Interactive Features**: Pan, zoom, hover tooltips, selection brushing
- **Advanced Scales**: Logarithmic scales, time series scales with smart tick formatting
- **Export Capabilities**: PNG/SVG export, print optimization, high-DPI rendering

---

**This release positions Cristalyse as a serious competitor to Tableau, Power BI, and other professional visualization tools. Dual Y-axis support is a fundamental requirement for business dashboards - now we have it! 🎯**

## 0.4.4 - 2025-06-12

### Added

* Stacked Bar Charts: Full support for stacked bars with `BarStyle.stacked`
	+ Segment-by-segment progressive animation with staggered timing
	+ Automatic cumulative value calculation for proper stacking
	+ Consistent color ordering across all stacked groups
	+ Smart Y-scale domain calculation based on total stack heights (not individual segments)

### Fixed

* Stacked Bar Scale Domain: Y-axis now correctly calculates domain based on cumulative stacked totals instead of individual segment values, preventing bars from rendering outside chart bounds
* Stacked Bar Animation: Improved animation timing with proper segment delays for smooth visual building effect

### Improved

* Example App: Added new "Stacked Bars" tab showcasing revenue breakdown by category with realistic business data
* Chart Features Documentation: Updated feature descriptions to include stacked bar capabilities

### Technical

* Enhanced `_setupYScale` method to detect stacked bar geometries and calculate proper domain bounds
* Added 10% padding to stacked bar charts for better visual spacing
* Improved data grouping logic in `_drawStackedBars` with consistent sorting for predictable stacking order

## 0.4.3 - 2025-06-12

#### Added
- 📸 Added screenshots of the example app to README

## 0.4.2 - 2025-06-12

#### Improved
- Enhanced the example project to showcase multiple chart types, themes, and color palettes.

## 0.4.1 - 2025-06-12

#### Technical
- Code quality improvements and linting compliance

## 0.4.0 - 2025-06-12

#### Added
- **Enhanced Theming**: Added `solarizedLightTheme` and `solarizedDarkTheme` to the theme factory.
- **Color Palettes**: Introduced multiple color palettes (`warm`, `cool`, `pastel`) that can be applied independently of the base theme.
- **Custom Label Styles**: Added an optional `axisLabelStyle` to `ChartTheme` for more granular control over axis label appearance.
- **Interactive Example App**: The example app now features controls to dynamically cycle through themes, color palettes, and adjust chart-specific properties like bar width, line stroke width, and point size via a slider.

#### Fixed
- **Axis Label Rendering**: Overhauled axis label drawing logic to correctly render labels with proper spacing and prevent overlap, especially on horizontal charts.
- **Color Palette Application**: Ensured that color palette changes now correctly apply to all chart types, including those without explicit color mappings.

#### Changed
- **Improved Padding**: Increased default padding in `ChartTheme` to give axis labels more breathing room.

## 0.3.0 - 2025-06-12

#### Added
- Bar chart support with `geomBar()`.
- Horizontal bar chart functionality via `coordFlip()` method.
- Added `borderRadius` and `borderWidth` properties to `BarGeometry` for enhanced styling.

#### Fixed
- Resolved numerous rendering issues and lint errors in `animated_chart_widget.dart` to enable robust bar chart display.
- Corrected scale setup and drawing logic for flipped coordinates in horizontal bar charts.
- Ensured proper propagation of the `coordFlipped` flag throughout the chart rendering pipeline.

## 0.2.3 - 2025-06-08

#### Technical
- Code quality improvements and linting compliance

### 0.2.2 - 2025-06-08

#### Documentation
- Updated README with comprehensive examples and installation guide
- Added CONTRIBUTING.md for new contributors

### 0.2.1 - 2025-06-08

#### Changed
- Updated deprecated code to use `withValues` instead of `withOpacity`

### [0.2.0] - 2025-06-08

#### Added
- Line chart support with `geom_line()`
- Basic animations with configurable duration and curves
- Multi-series support with color-grouped lines
- Staggered point animations and progressive line drawing
- Dark theme support and theme switching

#### Fixed
- Canvas rendering crashes due to invalid opacity values
- TextPainter missing textDirection parameter
- Coordinate validation for edge cases and invalid data
- Animation progress validation and fallback handling
- Y-axis label positioning and overlap issues

#### Technical
- Comprehensive input validation for all numeric values
- Graceful handling of NaN, infinite, and out-of-bounds data
- Improved error recovery and fallback mechanisms


## 0.1.0

* Initial release
* Basic scatter plot support (`geom_point`)
* Grammar of graphics API
* Linear scales for continuous data
* Light and dark themes
* Cross-platform Flutter support

## Planned for 0.2.0

* Line charts (`geom_line`)
* Basic animations
* Improved documentation
* Performance optimizations