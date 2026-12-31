# Accessibility

Check that people can understand and operate your screen with touch, a keyboard and a screen reader.

## Name each action

Prefer a visible label. For an icon, name the result of activating it. Avoid repeating its role in the label.

```dart
CButton.icon(searchIcon, label: 'Search messages', onPressed: search)
```

## Translate the built-in words

Camber says a few words by itself, such as “Close” and “Loading”. They are in English until you put a `CLabels` in the theme:

```dart
const CThemeData(
  extensions: [CLabels(close: 'Schließen', search: 'Suche')],
)
```

## Test the whole flow

1. Use Tab and Shift+Tab to move through controls. Check for a visible focus ring and a way to close overlays without touching the screen.
2. Turn on TalkBack or VoiceOver. Listen for the name, role, state and value of each control. Check that labels are spoken once.
3. Increase text size and try a narrow screen. Let labels wrap and keep actions reachable by scrolling.
4. Check both themes, high contrast and [reduced motion](motion.md). Pair error colors with text explaining how to recover.

## API

### CLabels

Every word that Camber says by itself, in English unless you set it.

Creates labels. Weekdays start with Monday, regardless of `firstWeekday`.

| Parameter | Default | Description |
| --- | --- | --- |
| `months`<br>`List<String>` | `const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']` | January through December. |
| `weekdays`<br>`List<String>` | `const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']` | Full names for screen readers. |
| `shortWeekdays`<br>`List<String>` | `const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']` | Short names for column headings. |
| `firstWeekday`<br>`int` | `DateTime.sunday` | The weekday in the first column, such as `DateTime.monday`. |
| `today`<br>`String` | `'Today'` | Announced for the current day. |
| `previousMonth`<br>`String` | `'Previous month'` | Goes back a month. |
| `nextMonth`<br>`String` | `'Next month'` | Goes forward a month. |
| `previousYear`<br>`String` | `'Previous year'` | Goes back a year. |
| `nextYear`<br>`String` | `'Next year'` | Goes forward a year. |
| `cancel`<br>`String` | `'Cancel'` | Leaves a dialog without doing anything. |
| `clear`<br>`String` | `'Clear'` | Empties a field. |
| `close`<br>`String` | `'Close'` | Closes a sheet, a dialog or a toast. |
| `back`<br>`String` | `'Back'` | Goes to the previous page. |
| `collapse`<br>`String` | `'Collapse'` | Makes a sidebar small. |
| `decrease`<br>`String` | `'Decrease'` | Lowers a number. |
| `dismiss`<br>`String` | `'Dismiss'` | Closes what is in front of the page. |
| `expand`<br>`String` | `'Expand'` | Shows more. |
| `hidePassword`<br>`String` | `'Hide password'` | Hides a password again. |
| `increase`<br>`String` | `'Increase'` | Raises a number. |
| `loading`<br>`String` | `'Loading'` | Something is on its way. |
| `loadFailed`<br>`String` | `"Couldn't load"` | Loading failed without a more specific message. |
| `more`<br>`String` | `'More'` | Shows hidden items. |
| `newItems`<br>`String` | `'new'` | Read after a destination with a dot. |
| `next`<br>`String` | `'Next'` | Goes forward. |
| `noResults`<br>`String` | `'No results'` | A search found nothing. |
| `ok`<br>`String` | `'OK'` | Agrees in a dialog. |
| `previous`<br>`String` | `'Previous'` | Goes back. |
| `pullToRefresh`<br>`String` | `'Pull to refresh'` | Shown while a list is pulled down, but not far enough yet. |
| `refresh`<br>`String` | `'Refresh'` | Loads new content. |
| `refreshing`<br>`String` | `'Refreshing…'` | New content is loading. |
| `releaseToRefresh`<br>`String` | `'Release to refresh'` | Shown once a list is pulled down far enough. |
| `remove`<br>`String` | `'Remove'` | Takes something away. |
| `resize`<br>`String` | `'Resize'` | Changes the height of a sheet. |
| `retry`<br>`String` | `'Retry'` | Tries a failed operation again. |
| `search`<br>`String` | `'Search'` | Looks for something. |
| `select`<br>`String` | `'Select'` | Chooses a row. |
| `selectAll`<br>`String` | `'Select all'` | Chooses every row. |
| `suggestions`<br>`String` | `'Suggestions'` | What a field with suggestions shows. |
| `am`<br>`String` | `'AM'` | Before noon. |
| `pm`<br>`String` | `'PM'` | After noon. |
| `now`<br>`String` | `'Now'` | Picks the current time. |
| `done`<br>`String` | `'Done'` | Agrees with what was picked. |
| `showPassword`<br>`String` | `'Show password'` | Makes a password readable. |
| `hour`<br>`String` | `'Hour'` | The hour of a time. |
| `minute`<br>`String` | `'Minute'` | The minute of a time. |
| `brightness`<br>`String` | `'Brightness'` | How light a color is. |
| `hex`<br>`String` | `'Hex'` | The code of a color, such as FF8800. |
| `hue`<br>`String` | `'Hue'` | Which color of the rainbow it is. |
| `opacity`<br>`String` | `'Opacity'` | How much a color covers what is behind it. |
| `saturation`<br>`String` | `'Saturation'` | How strong a color is. |
| `sortedAscending`<br>`String` | `'Sorted ascending'` | A column with the lowest value first. |
| `sortedDescending`<br>`String` | `'Sorted descending'` | A column with the highest value first. |
| `firstPage`<br>`String` | `'First page'` | Goes to the first page of a list. |
| `lastPage`<br>`String` | `'Last page'` | Goes to the last page of a list. |
| `formatNumber`<br>`String Function(int value)` | `_decimal` | Writes days and years. |
| `pageNumber`<br>`String Function(String number)` | `_page` | Names one page of a list for screen readers. Gets its number as text. |

The nearest theme's labels, or English.

| Parameter | Default | Description |
| --- | --- | --- |
| `context`<br>`BuildContext` | **Required** |  |


