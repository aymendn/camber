# Calendar

Pick a single day or an inclusive date range on a month grid.

## Usage

```dart
CCalendar(
  value: day,
  onChanged: (value) => setState(() => day = value),
  isUnavailable: (day) => day.weekday == DateTime.sunday,
)
```

## Select a range

A `CDateRange` is a record with a `start` and an `end`. The user can choose either end first. A range cannot cross an unavailable day.

```dart
CCalendar.range(
  value: stay,
  firstDate: DateTime.now(),
  onChanged: (value) => setState(() => stay = value),
)
```

## Translate it

Calendars and date fields take their words from the `CLabels` in the [theme](theming.md). `firstWeekday` changes the order of the days.

```dart
const CThemeData(
  extensions: [CLabels(firstWeekday: DateTime.monday, today: 'Heute')],
)
```

## Navigate by keyboard

Move with the arrow keys and select with Enter or Space. Page Up and Page Down change months. Hold Shift to change years. Alt+Up opens the month or year chooser.

## Draw your own days

`dayBuilder` gets each day and its number, for example to put a price below it. `displayedMonth` and `onMonthChanged` control which month is shown.

## API

### CCalendar

Picks a day or a pair of days. Only year, month and day are used.

Picks one day. A null callback disables selection.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`DateTime?` | **Required** | The chosen day. |
| `onChanged`<br>`ValueChanged<DateTime>?` | **Required** | Called with a local date. |
| `firstDate`<br>`DateTime?` | `null` | The earliest allowed day, inclusive. |
| `lastDate`<br>`DateTime?` | `null` | The latest allowed day, inclusive. |
| `isUnavailable`<br>`bool Function(DateTime day)?` | `null` | Days that cannot be chosen or crossed. A tap past one starts a new range. |
| `displayedMonth`<br>`DateTime?` | `null` | Any day of the month to show. By default, it starts with the one of the value. Changing it turns the page. |
| `onMonthChanged`<br>`ValueChanged<DateTime>?` | `null` | Called with the first day of the month that came into view. |
| `dayBuilder`<br>`Widget Function(BuildContext context, DateTime day, Widget number)?` | `null` | Builds the content of a day around its number, for example to add a dot. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus for the whole grid. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `style`<br>`CCalendarStyle?` | `null` | Changes the look of this calendar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CCalendar.range

Picks both ends in either order. Reports only complete ranges.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`CDateRange?` | **Required** | The chosen range. |
| `onChanged`<br>`ValueChanged<CDateRange>?` | **Required** | Called with the earlier day first. |
| `firstDate`<br>`DateTime?` | `null` | The earliest allowed day, inclusive. |
| `lastDate`<br>`DateTime?` | `null` | The latest allowed day, inclusive. |
| `isUnavailable`<br>`bool Function(DateTime day)?` | `null` | Days that cannot be chosen or crossed. A tap past one starts a new range. |
| `displayedMonth`<br>`DateTime?` | `null` | Any day of the month to show. By default, it starts with the one of the value. Changing it turns the page. |
| `onMonthChanged`<br>`ValueChanged<DateTime>?` | `null` | Called with the first day of the month that came into view. |
| `dayBuilder`<br>`Widget Function(BuildContext context, DateTime day, Widget number)?` | `null` | Builds the content of a day around its number, for example to add a dot. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus for the whole grid. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `style`<br>`CCalendarStyle?` | `null` | Changes the look of this calendar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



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



### CCalendarStyle

The look of a `CCalendar`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `day`<br>`CPartStyle?` | `null` | Each day. Its `selected` state is for the chosen ones. |
| `today`<br>`CColor?` | `null` | The number and dot of today. |
| `range`<br>`CColor?` | `null` | The fill between two chosen days. |
| `header`<br>`TextStyle?` | `null` | The font of the month. |
| `weekday`<br>`TextStyle?` | `null` | The font of the names of days. |


