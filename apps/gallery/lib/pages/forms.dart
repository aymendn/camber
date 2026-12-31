import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:flutter/widgets.dart';

const formPage = GalleryPage(
  id: 'form',
  title: 'Form',
  summary: 'Checks fields together and submits them.',
  playground: formPlayground,
  builder: _form,
);

const autocompletePage = GalleryPage(
  id: 'autocomplete',
  title: 'Autocomplete',
  summary: 'Suggests options while people type.',
  keywords: 'suggestions typeahead',
  playground: autocompletePlayground,
  builder: _autocomplete,
);

const timeFieldPage = GalleryPage(
  id: 'time-field',
  title: 'Time field',
  summary: 'Picks a time of the day.',
  keywords: 'clock picker',
  playground: timeFieldPlayground,
  builder: _timeField,
);

const toggleGroupPage = GalleryPage(
  id: 'toggle-group',
  title: 'Toggle group',
  summary: 'Buttons that stay on, in any combination.',
  keywords: 'toolbar',
  playground: toggleGroupPlayground,
  builder: _toggleGroup,
);

Widget _narrow(Widget child) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: child,
  ),
);

Widget _form(BuildContext context) => demos([
  Demo(
    title: 'Sign up',
    note: 'Press the button to see what is missing. It waits for the server.',
    code: '''
CForm(
  onSubmit: () => api.signUp(email, password),
  child: Column(
    spacing: 16,
    children: [
      CTextField(
        label: 'Email',
        validator: CValidators.all([CValidators.required(), CValidators.email()]),
        onChanged: (value) => email = value,
      ),
      CTextField.password(
        label: 'Password',
        validator: CValidators.all([CValidators.required(), CValidators.minLength(8)]),
        onChanged: (value) => password = value,
      ),
      const CButton.submit('Create account'),
    ],
  ),
)''',
    child: _narrow(const _SignUp()),
  ),
  Demo(
    title: 'Every input takes part',
    code: '''
CSelect<String>(
  label: 'Country',
  value: country,
  validator: CValidators.required('Pick a country'),
  onChanged: (value) => setState(() => country = value),
  options: countries,
)''',
    child: _narrow(const _Shipping()),
  ),
]);

class _SignUp extends StatefulWidget {
  const new();

  @override
  State<_SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<_SignUp> {
  String _email = '';

  Future<void> _submit() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) CToast.show(context, 'Welcome, $_email', color: .success);
  }

  @override
  Widget build(BuildContext context) => CForm(
    onSubmit: _submit,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CTextField(
          label: 'Email',
          placeholder: 'ana@example.com',
          keyboardType: TextInputType.emailAddress,
          validator: CValidators.all([
            CValidators.required(),
            CValidators.email(),
          ]),
          onChanged: (value) => _email = value,
        ),
        CTextField.password(
          description: 'At least 8 characters.',
          validator: CValidators.all([
            CValidators.required(),
            CValidators.minLength(8),
          ]),
        ),
        const CButton.submit('Create account'),
      ],
    ),
  );
}

class _Shipping extends StatefulWidget {
  const new();

  @override
  State<_Shipping> createState() => _ShippingState();
}

class _ShippingState extends State<_Shipping> {
  String? _country;
  DateTime? _day;
  bool _terms = false;

  @override
  Widget build(BuildContext context) => CForm(
    onSubmit: () => CToast.show(context, 'Order placed', color: .success),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CSelect<String>(
          label: 'Country',
          placeholder: 'Choose a country',
          value: _country,
          validator: CValidators.required('Pick a country'),
          onChanged: (value) => setState(() => _country = value),
          options: const [
            COption('Japan', value: 'jp'),
            COption('Morocco', value: 'ma'),
            COption('Norway', value: 'no'),
          ],
        ),
        CDateField(
          label: 'Delivery day',
          placeholder: 'Choose a day',
          firstDate: DateTime.now(),
          value: _day,
          validator: CValidators.required('Pick a day'),
          onChanged: (value) => setState(() => _day = value),
        ),
        CCheckbox(
          label: 'I agree to the terms',
          value: _terms,
          validator: CValidators.required('Agree to go on'),
          onChanged: (value) => setState(() => _terms = value),
        ),
        const CButton.submit('Place order'),
      ],
    ),
  );
}

const _cities = [
  'Amsterdam', 'Athens', 'Barcelona', 'Berlin', 'Casablanca', 'Copenhagen', //
  'Kyoto',
  'Lisbon',
  'London',
  'Madrid',
  'Marrakesh',
  'Marseille',
  'Mexico City',
  'Milan', 'New York', 'Oslo', 'Paris', 'Porto', 'Rabat', 'Rome', 'Tokyo',
];

Future<List<COption<String>>> _search(String text) async {
  await Future<void>.delayed(const Duration(milliseconds: 250));
  return [
    for (final city in _cities)
      if (city.toLowerCase().contains(text.toLowerCase()))
        COption(city, value: city),
  ];
}

Widget _autocomplete(BuildContext context) => demos([
  Demo(
    title: 'City',
    note: 'Type “ma”. The arrow keys and Enter work too.',
    code: '''
CAutocomplete(
  label: 'City',
  onSearch: (text) async => [
    for (final city in await api.cities(text)) COption(city, value: city),
  ],
  onSelected: (value) => setState(() => city = value),
)''',
    child: _narrow(
      CAutocomplete<String>(
        label: 'City',
        placeholder: 'Where to?',
        leading: DemoIcon.search.widget,
        onSearch: _search,
        onSelected: (_) {},
      ),
    ),
  ),
  Demo(
    title: 'Style',
    code: '''
CAutocomplete(
  style: const .new(field: .new(radius: .full), menu: .new(maxHeight: 160)),
  onSearch: api.search,
  onSelected: choose,
)''',
    child: _narrow(
      CAutocomplete<String>(
        placeholder: 'Where to?',
        style: const .new(
          field: .new(radius: .full),
          menu: .new(maxHeight: 160),
        ),
        onSearch: _search,
        onSelected: (_) {},
      ),
    ),
  ),
]);

Widget _timeField(BuildContext context) => demos([
  Demo(
    title: 'Reminder',
    code: '''
CTimeField(
  label: 'Reminder',
  value: reminder,
  minuteStep: 5,
  onChanged: (value) => setState(() => reminder = value),
)''',
    child: _narrow(
      Stateful<CTime?>(
        initial: const CTime(9, 30),
        builder: (value, change) => CTimeField(
          label: 'Reminder',
          placeholder: 'Choose a time',
          value: value,
          minuteStep: 5,
          onChanged: change,
          onCleared: () => change(null),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Opening hours',
    note: 'Only times from 9 to 18 can be chosen.',
    code: '''
CTimeField(
  label: 'Pickup',
  min: const CTime(9),
  max: const CTime(18),
  minuteStep: 15,
  value: pickup,
  onChanged: (value) => setState(() => pickup = value),
)''',
    child: _narrow(
      Stateful<CTime?>(
        initial: null,
        builder: (value, change) => CTimeField(
          label: 'Pickup',
          placeholder: 'Choose a time',
          min: const CTime(9),
          max: const CTime(18),
          minuteStep: 15,
          value: value,
          onChanged: change,
        ),
      ),
    ),
  ),
  Demo(
    title: 'In the page',
    code: '''
CTimePicker(
  value: alarm,
  onChanged: (value) => setState(() => alarm = value),
)''',
    child: _narrow(
      CCard(
        child: Stateful<CTime>(
          initial: const CTime(7, 15),
          builder: (value, change) =>
              CTimePicker(value: value, onChanged: change),
        ),
      ),
    ),
  ),
]);

const List<COption<int>> _days = [
  COption('Monday', value: 1),
  COption('Tuesday', value: 2),
  COption('Wednesday', value: 3),
  COption('Thursday', value: 4),
  COption('Friday', value: 5),
];

Widget _toggleGroup(BuildContext context) => demos([
  Demo(
    title: 'Toolbar',
    note: 'Compact groups show only the icons. The labels become tooltips.',
    code: '''
CToggleGroup(
  value: filters,
  onChanged: (value) => setState(() => filters = value),
  compact: true,
  options: const [
    COption('Starred', value: 'star', leading: Icon(starIcon)),
    COption('Liked', value: 'heart', leading: Icon(heartIcon)),
  ],
)''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Stateful<Set<String>>(
        initial: const {'Starred'},
        builder: (value, change) => CToggleGroup<String>(
          semanticLabel: 'Filters',
          value: value,
          onChanged: change,
          compact: true,
          options: [
            for (final (label, icon) in const [
              ('Starred', DemoIcon.star),
              ('Liked', DemoIcon.heart),
              ('Alerts', DemoIcon.bell),
            ])
              COption(label, value: label, leading: icon.widget),
          ],
        ),
      ),
    ),
  ),
  Demo(
    title: 'With labels',
    code: '''
CToggleGroup(
  value: days,
  color: .green,
  onChanged: (value) => setState(() => days = value),
  options: weekdays,
)''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Stateful<Set<int>>(
        initial: const {1, 3},
        builder: (value, change) => CToggleGroup<int>(
          semanticLabel: 'Days',
          value: value,
          color: .green,
          onChanged: change,
          options: _days,
        ),
      ),
    ),
  ),
  Demo(
    title: 'At most one',
    code: '''
CToggleGroup.single(
  value: align,
  onChanged: (value) => setState(() => align = value),
  variant: .outline,
  options: const [
    COption('Left', value: 'left'),
    COption('Right', value: 'right'),
  ],
)''',
    child: Stateful<String?>(
      initial: 'left',
      builder: (value, change) => CToggleGroup<String>.single(
        value: value,
        onChanged: change,
        variant: .outline,
        options: const [
          COption('Left', value: 'left'),
          COption('Center', value: 'center'),
          COption('Right', value: 'right'),
        ],
      ),
    ),
  ),
]);
