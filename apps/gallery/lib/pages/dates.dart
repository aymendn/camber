import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:flutter/widgets.dart';

const calendarPage = GalleryPage(
  id: 'calendar',
  title: 'Calendar',
  summary: 'Picks one day or a range of days.',
  keywords: 'date picker range',
  playground: calendarPlayground,
  builder: _calendar,
);

const dateFieldPage = GalleryPage(
  id: 'date-field',
  title: 'Date field',
  summary: 'Opens a calendar in a sheet or a popover.',
  keywords: 'picker',
  playground: dateFieldPlayground,
  builder: _dateField,
);

Widget _card(Widget child) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: CCard(
    style: const CCardStyle(padding: EdgeInsets.all(10)),
    child: child,
  ),
);

Widget _calendar(BuildContext context) {
  final now = DateTime.now();
  final stay = (
    start: DateTime(now.year, now.month + 1, 10),
    end: DateTime(now.year, now.month + 1, 18),
  );
  return demos([
    Demo(
      title: 'Book a stay',
      note: 'Choose check-in and check-out. Swipe to change months.',
      code: '''
CCalendar.range(
  firstDate: DateTime.now(),
  value: stay,
  onChanged: (dates) => setState(() => stay = dates),
)''',
      child: _card(
        Stateful<CDateRange>(
          initial: stay,
          builder: (value, change) =>
              CCalendar.range(value: value, onChanged: change, firstDate: now),
        ),
      ),
    ),
    Demo(
      title: 'Delivery day',
      note: 'No deliveries on Sundays. Tap the month to jump ahead.',
      code: '''
CCalendar(
  value: delivery,
  isUnavailable: (day) => day.weekday == DateTime.sunday,
  onChanged: (day) => setState(() => delivery = day),
)''',
      child: _card(
        Stateful<DateTime?>(
          initial: null,
          builder: (value, change) => CCalendar(
            value: value,
            onChanged: change,
            firstDate: now,
            lastDate: DateTime(now.year, now.month + 3, now.day),
            isUnavailable: (day) => day.weekday == DateTime.sunday,
          ),
        ),
      ),
    ),
  ]);
}

Widget _dateField(BuildContext context) {
  final now = DateTime.now();
  return demos([
    Demo(
      title: 'Appointment',
      code: '''
CDateField(
  label: 'Visit date',
  placeholder: 'Choose a day',
  value: visit,
  onChanged: (day) => setState(() => visit = day),
)''',
      child: Stateful<DateTime?>(
        initial: null,
        builder: (value, change) => CDateField(
          label: 'Visit date',
          placeholder: 'Choose a day',
          description: 'Appointments are available Monday to Friday.',
          value: value,
          onChanged: change,
          firstDate: now,
          isUnavailable: (day) => day.weekday > DateTime.friday,
        ),
      ),
    ),
    Demo(
      title: 'With a time',
      code: '''
CDateField(
  label: 'Starts',
  time: true,
  value: start,
  onChanged: (value) => setState(() => start = value),
)''',
      child: Stateful<DateTime?>(
        initial: null,
        builder: (value, change) => CDateField(
          label: 'Starts',
          placeholder: 'Choose a day and time',
          time: true,
          value: value,
          onChanged: change,
        ),
      ),
    ),
    Demo(
      title: 'Time away',
      child: Stateful<CDateRange?>(
        initial: null,
        builder: (value, change) => CDateField.range(
          label: 'Vacation dates',
          placeholder: 'Choose your dates',
          value: value,
          onChanged: change,
          firstDate: now,
        ),
      ),
    ),
    Demo(
      title: 'Validation',
      child: Stateful<DateTime?>(
        initial: null,
        builder: (value, change) => CDateField(
          label: 'Date of birth',
          placeholder: 'Choose a day',
          lastDate: now,
          value: value,
          onChanged: change,
          error: value == null ? 'Enter your date of birth.' : null,
        ),
      ),
    ),
  ]);
}
