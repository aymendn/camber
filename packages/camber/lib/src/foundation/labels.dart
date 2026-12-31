import 'package:camber/src/foundation/time.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Two calendar days, including both ends.
typedef CDateRange = ({DateTime start, DateTime end});

/// Every word that Camber says by itself, in English unless you set it.
///
/// ```dart
/// CThemeData(
///   extensions: [
///     CLabels(search: 'Suche', noResults: 'Nichts gefunden'),
///   ],
/// )
/// ```
@immutable
class CLabels {
  /// Creates labels. Weekdays start with Monday, regardless of [firstWeekday].
  const new({
    this.months = const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    this.weekdays = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    this.shortWeekdays = const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
    this.firstWeekday = DateTime.sunday,
    this.today = 'Today',
    this.previousMonth = 'Previous month',
    this.nextMonth = 'Next month',
    this.previousYear = 'Previous year',
    this.nextYear = 'Next year',
    this.cancel = 'Cancel',
    this.clear = 'Clear',
    this.close = 'Close',
    this.back = 'Back',
    this.collapse = 'Collapse',
    this.decrease = 'Decrease',
    this.dismiss = 'Dismiss',
    this.expand = 'Expand',
    this.hidePassword = 'Hide password',
    this.increase = 'Increase',
    this.loading = 'Loading',
    this.loadFailed = "Couldn't load",
    this.more = 'More',
    this.newItems = 'new',
    this.next = 'Next',
    this.noResults = 'No results',
    this.ok = 'OK',
    this.previous = 'Previous',
    this.pullToRefresh = 'Pull to refresh',
    this.refresh = 'Refresh',
    this.refreshing = 'Refreshing…',
    this.releaseToRefresh = 'Release to refresh',
    this.remove = 'Remove',
    this.resize = 'Resize',
    this.retry = 'Retry',
    this.search = 'Search',
    this.select = 'Select',
    this.selectAll = 'Select all',
    this.suggestions = 'Suggestions',
    this.am = 'AM',
    this.pm = 'PM',
    this.now = 'Now',
    this.done = 'Done',
    this.showPassword = 'Show password',
    this.hour = 'Hour',
    this.minute = 'Minute',
    this.brightness = 'Brightness',
    this.hex = 'Hex',
    this.hue = 'Hue',
    this.opacity = 'Opacity',
    this.saturation = 'Saturation',
    this.sortedAscending = 'Sorted ascending',
    this.sortedDescending = 'Sorted descending',
    this.firstPage = 'First page',
    this.lastPage = 'Last page',
    this.formatNumber = _decimal,
    this.pageNumber = _page,
  }) : assert(
         firstWeekday >= 1 && firstWeekday <= 7,
         'Use a DateTime weekday.',
       );

  /// The nearest theme's labels, or English.
  factory of(BuildContext context) =>
      CTheme.of(context).maybeExtension<CLabels>() ?? const CLabels();

  static String _page(String number) => 'Page $number';

  static String _decimal(int value) => value.toString();

  /// January through December.
  final List<String> months;

  /// Full names for screen readers.
  final List<String> weekdays;

  /// Short names for column headings.
  final List<String> shortWeekdays;

  /// The weekday in the first column, such as [DateTime.monday].
  final int firstWeekday;

  /// Announced for the current day.
  final String today;

  /// Goes back a month.
  final String previousMonth;

  /// Goes forward a month.
  final String nextMonth;

  /// Goes back a year.
  final String previousYear;

  /// Goes forward a year.
  final String nextYear;

  /// Leaves a dialog without doing anything.
  final String cancel;

  /// Empties a field.
  final String clear;

  /// Closes a sheet, a dialog or a toast.
  final String close;

  /// Goes to the previous page.
  final String back;

  /// Makes a sidebar small.
  final String collapse;

  /// Lowers a number.
  final String decrease;

  /// Closes what is in front of the page.
  final String dismiss;

  /// Shows more.
  final String expand;

  /// Hides a password again.
  final String hidePassword;

  /// Raises a number.
  final String increase;

  /// Something is on its way.
  final String loading;

  /// Loading failed without a more specific message.
  final String loadFailed;

  /// Shows hidden items.
  final String more;

  /// Read after a destination with a dot.
  final String newItems;

  /// Goes forward.
  final String next;

  /// A search found nothing.
  final String noResults;

  /// Agrees in a dialog.
  final String ok;

  /// Goes back.
  final String previous;

  /// Shown while a list is pulled down, but not far enough yet.
  final String pullToRefresh;

  /// Loads new content.
  final String refresh;

  /// New content is loading.
  final String refreshing;

  /// Shown once a list is pulled down far enough.
  final String releaseToRefresh;

  /// Takes something away.
  final String remove;

  /// Changes the height of a sheet.
  final String resize;

  /// Tries a failed operation again.
  final String retry;

  /// Looks for something.
  final String search;

  /// Chooses a row.
  final String select;

  /// Chooses every row.
  final String selectAll;

  /// What a field with suggestions shows.
  final String suggestions;

  /// Before noon.
  final String am;

  /// After noon.
  final String pm;

  /// Picks the current time.
  final String now;

  /// Agrees with what was picked.
  final String done;

  /// Makes a password readable.
  final String showPassword;

  /// The hour of a time.
  final String hour;

  /// The minute of a time.
  final String minute;

  /// How light a color is.
  final String brightness;

  /// The code of a color, such as FF8800.
  final String hex;

  /// Which color of the rainbow it is.
  final String hue;

  /// How much a color covers what is behind it.
  final String opacity;

  /// How strong a color is.
  final String saturation;

  /// Goes to the last page of a list.
  final String lastPage;

  /// Goes to the first page of a list.
  final String firstPage;

  /// A column with the highest value first.
  final String sortedDescending;

  /// A column with the lowest value first.
  final String sortedAscending;

  /// Writes days and years.
  final String Function(int value) formatNumber;

  /// Names one page of a list for screen readers. Gets its number as text.
  final String Function(String number) pageNumber;

  /// The month heading.
  String monthYear(DateTime day) =>
      '${months[day.month - 1]} ${formatNumber(day.year)}';

  /// The date shown in a field.
  String date(DateTime day) =>
      '${months[day.month - 1]} ${formatNumber(day.day)}, '
      '${formatNumber(day.year)}';

  /// The time shown in a field, with 12 or 24 hours like on the device.
  String time(BuildContext context, CTime time) {
    final minutes = formatNumber(time.minute).padLeft(2, formatNumber(0));
    if (MediaQuery.alwaysUse24HourFormatOf(context)) {
      return '${formatNumber(time.hour).padLeft(2, formatNumber(0))}:$minutes';
    }
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '${formatNumber(hour)}:$minutes ${time.hour < 12 ? am : pm}';
  }

  /// The range shown in a field.
  String range(CDateRange days) {
    final (:start, :end) = days;
    if (start.year == end.year && start.month == end.month) {
      return '${months[start.month - 1]} ${formatNumber(start.day)}–'
          '${formatNumber(end.day)}, ${formatNumber(end.year)}';
    }
    return '${date(start)} – ${date(end)}';
  }

  /// The full date read by a screen reader.
  String fullDate(DateTime day) => '${weekdays[day.weekday - 1]}, ${date(day)}';
}
