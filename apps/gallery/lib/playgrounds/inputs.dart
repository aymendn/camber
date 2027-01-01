import 'package:camber/camber.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

void _noop() {}

const String _error = 'Check this again.';

Playground buttonPlayground(BuildContext context) {
  final variant = variantControl();
  const color = PlaygroundColor();
  final size = sizeControl();
  final leading = PlaygroundToggle.on(
    'Icon before',
    'leading: const Icon(plusIcon)',
  );
  final trailing = PlaygroundToggle.on(
    'Icon after',
    'trailing: const Icon(arrowIcon)',
  );
  const loading = PlaygroundToggle('Loading', false, param: 'loading');
  const expand = PlaygroundToggle('Full width', false, param: 'expand');
  const enabled = interactiveControl;
  return Playground(
    controls: [
      variant,
      color,
      size,
      leading,
      trailing,
      loading,
      expand,
      enabled,
    ],
    builder: (context, v) => CButton(
      'New project',
      onPressed: v(enabled) ? _noop : null,
      variant: v(variant),
      color: v(color),
      size: v(size),
      leading: v(leading) ? DemoIcon.plus.widget : null,
      trailing: v(trailing) ? DemoIcon.arrow.widget : null,
      loading: v(loading),
      expand: v(expand),
    ),
    code: (v) => v.write('CButton', [
      "'New project'",
      if (v(enabled)) 'onPressed: create' else 'onPressed: null',
    ]),
  );
}

Playground textFieldPlayground(BuildContext context) {
  const kinds = {'Text': '', 'Password': '.password', 'Search': '.search'};
  const kind = PlaygroundChoice('Kind', '', kinds);
  final variant = PlaygroundChoice<CFieldVariant?>('Variant', null, {
    'Default': null,
    for (final value in CFieldVariant.values) value.name: value,
  }, param: 'variant');
  final size = sizeControl();
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'Shown to everyone.'",
  );
  final leading = PlaygroundToggle.on('Icon', 'leading: const Icon(userIcon)');
  const clearable = PlaygroundToggle('Clearable', false);
  const readOnly = PlaygroundToggle('Read only', false);
  final error = errorControl;
  const enabled = enabledControl;
  return Playground(
    controls: [
      kind,
      variant,
      size,
      description,
      leading,
      clearable,
      readOnly,
      error,
      enabled,
    ],
    builder: (context, v) {
      final help = v(description) ? 'Shown to everyone.' : null;
      final icon = v(leading) ? DemoIcon.heart.widget : null;
      return switch (v(kind)) {
        '.password' => CTextField.password(
          placeholder: 'At least 8 characters',
          description: help,
          leading: icon,
          variant: v(variant) ?? .surface,
          size: v(size),
          error: v(error) ? _error : null,
          enabled: v(enabled),
        ),
        '.search' => CTextField.search(
          placeholder: 'Search',
          variant: v(variant) ?? .inset,
          size: v(size),
          enabled: v(enabled),
        ),
        _ => CTextField(
          label: 'Name',
          placeholder: 'Lina Haddad',
          description: help,
          leading: icon,
          variant: v(variant) ?? .surface,
          size: v(size),
          clearable: v(clearable),
          readOnly: v(readOnly),
          error: v(error) ? _error : null,
          enabled: v(enabled),
        ),
      };
    },
    code: (v) => switch (v(kind)) {
      '.password' => v.write(
        'CTextField.password',
        ['onChanged: (value) => password = value'],
        of: [variant, size, description, leading, error, enabled],
      ),
      '.search' => v.write(
        'CTextField.search',
        ["placeholder: 'Search'", 'onChanged: search'],
        of: [variant, size, enabled],
      ),
      _ => v.write('CTextField', [
        "label: 'Name'",
        "placeholder: 'Lina Haddad'",
        if (v(clearable)) 'clearable: true',
        if (v(readOnly)) 'readOnly: true',
        'onChanged: (value) => name = value',
      ]),
    },
  );
}

typedef _Format = ({
  String label,
  String placeholder,
  String code,
  TextInputFormatter formatter,
});

const Map<String, _Format> _formats = {
  'US phone': (
    label: 'Phone',
    placeholder: '(555) 123-4567',
    code: 'CMaskFormatter.usPhone()',
    formatter: CMaskFormatter.usPhone(),
  ),
  'Card': (
    label: 'Card number',
    placeholder: '1234 5678 9012 3456',
    code: 'CMaskFormatter.card()',
    formatter: CMaskFormatter.card(),
  ),
  'Card expiry': (
    label: 'Expires',
    placeholder: 'MM/YY',
    code: 'CMaskFormatter.expiry()',
    formatter: CMaskFormatter.expiry(),
  ),
  'Own pattern': (
    label: 'Booking reference',
    placeholder: 'ABC-1234',
    code: "CMaskFormatter('AAA-####')",
    formatter: CMaskFormatter('AAA-####'),
  ),
  'Money': (
    label: 'Price',
    placeholder: '0.00',
    code: 'CCurrencyFormatter()',
    formatter: CCurrencyFormatter(),
  ),
  'Money in euros': (
    label: 'Price',
    placeholder: '0,00',
    code: "CCurrencyFormatter(groupSeparator: '.', decimalSeparator: ',')",
    formatter: CCurrencyFormatter(groupSeparator: '.', decimalSeparator: ','),
  ),
};

Playground inputFormattingPlayground(BuildContext context) {
  // What was typed in each format, by its placeholder.
  const typed = PlaygroundState<Map<String, String>>('typed', {});
  final format = PlaygroundChoice<_Format>(
    'Format',
    _formats.values.first,
    _formats,
  );
  final size = sizeControl();
  const clearable = PlaygroundToggle('Clearable', false, param: 'clearable');
  const enabled = enabledControl;
  return Playground(
    controls: [typed, format, size, clearable, enabled],
    builder: (context, v) {
      final (:label, :placeholder, :formatter, code: _) = v(format);
      final text = v(typed)[placeholder] ?? '';
      return CTextField(
        key: ValueKey(placeholder),
        initialValue: text,
        label: label,
        placeholder: placeholder,
        description: switch (formatter) {
          CMaskFormatter() =>
            "unmask: '${formatter.unmask(text)}', "
                'isComplete: ${formatter.isComplete(text)}',
          CCurrencyFormatter() => 'parse: ${formatter.parse(text)}',
          _ => null,
        },
        prefixText: placeholder == '0.00' ? r'$' : null,
        suffixText: placeholder == '0,00' ? '€' : null,
        textDirection: .ltr,
        inputFormatters: [formatter],
        size: v(size),
        clearable: v(clearable),
        enabled: v(enabled),
        onChanged: (next) => v.set(typed, {...v(typed), placeholder: next}),
      );
    },
    code: (v) => v.write('CTextField', [
      "label: '${v(format).label}'",
      if (v(format).placeholder == '0.00') r"prefixText: r'$'",
      if (v(format).placeholder == '0,00') "suffixText: '€'",
      'inputFormatters: const [${v(format).code}]',
      'onChanged: (text) => save(text)',
    ]),
  );
}

Playground codeFieldPlayground(BuildContext context) {
  const length = PlaygroundSlider('Length', 6, min: 3, max: 8, param: 'length');
  const grouped = PlaygroundToggle('Groups of 3', false);
  final variant = fieldVariantControl();
  const digits = PlaygroundToggle('Only digits', true, param: 'digitsOnly');
  const hidden = PlaygroundToggle('Hidden', false, param: 'obscureText');
  final error = errorControl;
  const enabled = enabledControl;
  return Playground(
    controls: [length, variant, grouped, digits, hidden, error, enabled],
    builder: (context, v) => COtpField(
      key: ValueKey(v(length)),
      label: 'Enter the code',
      length: v(length).round(),
      groupLength: v(grouped) ? 3 : null,
      variant: v(variant),
      digitsOnly: v(digits),
      obscureText: v(hidden),
      error: v(error) ? _error : null,
      enabled: v(enabled),
      onCompleted: (code) => CToast.show(context, 'Got $code'),
    ),
    code: (v) => v.write('COtpField', [
      "label: 'Enter the code'",
      if (v(grouped)) 'groupLength: 3',
      'onCompleted: verify',
    ]),
  );
}

Playground numberFieldPlayground(BuildContext context) {
  const value = PlaygroundState<double?>('value', 4);
  const step = PlaygroundChoice<double>('Step', 1, {
    '1': 1,
    '5': 5,
    '¼': .25,
  }, param: 'step');
  const max = PlaygroundSlider('Max', 12, min: 5, max: 50);
  final variant = fieldVariantControl();
  const compact = PlaygroundToggle('Compact', false, param: 'compact');
  final unit = PlaygroundToggle.on('Unit', "suffixText: 'kg'");
  const readOnly = PlaygroundToggle('Read only', false, param: 'readOnly');
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    controls: [
      value,
      step,
      max,
      variant,
      compact,
      unit,
      readOnly,
      error,
      enabled,
    ],
    builder: (context, v) => CNumberField<double>(
      label: v(compact) ? null : 'Amount',
      semanticLabel: 'Amount',
      value: v(value)?.clamp(0, v(max)),
      min: 0,
      max: v(max),
      step: v(step),
      decimals: v(step) < 1 ? 2 : 0,
      variant: v(variant),
      compact: v(compact),
      suffixText: v(unit) ? 'kg' : null,
      readOnly: v(readOnly),
      error: v(error) ? _error : null,
      onChanged: v(enabled) ? (next) => v.set(value, next) : null,
      onCleared: () => v.set(value, null),
    ),
    code: (v) => v.write('CNumberField', [
      if (v(compact)) "semanticLabel: 'Amount'" else "label: 'Amount'",
      'value: amount',
      'min: 0',
      'max: ${playgroundNumber(v(max))}',
      if (v(step) < 1) 'decimals: 2',
      saves('amount', enabled: v(enabled)),
    ]),
  );
}

const List<COption<String>> _roles = [
  COption('Viewer', value: 'viewer', description: 'Can look around'),
  COption('Editor', value: 'editor', description: 'Can change content'),
  COption('Admin', value: 'admin', description: 'Can also invite people'),
  COption('Owner', value: 'owner', enabled: false),
];

Playground selectPlayground(BuildContext context) {
  const one = PlaygroundState<String?>('one', null);
  const many = PlaygroundState<Set<String>>('many', {'viewer', 'editor'});
  const multiple = PlaygroundToggle('Multiple', false);
  final presentation = presentationControl();
  final variant = fieldVariantControl();
  const searchable = PlaygroundToggle('Search', false, param: 'searchable');
  const clearable = PlaygroundToggle('Clearable', false);
  final footer = PlaygroundToggle.on(
    'Footer',
    "footer: CButton('Invite someone', onPressed: invite)",
  );
  const loading = PlaygroundToggle('Loading', false, param: 'loading');
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    controls: [
      one,
      many,
      presentation,
      variant,
      multiple,
      searchable,
      clearable,
      footer,
      loading,
      error,
      enabled,
    ],
    builder: (context, v) {
      final below = v(footer)
          ? CButton(
              'Invite someone',
              variant: .ghost,
              expand: true,
              onPressed: () => CToast.show(context, 'Invitation sent'),
            )
          : null;
      return v(multiple)
          ? CSelect<String>.multiple(
              label: 'Roles',
              placeholder: 'Choose some',
              value: v(many),
              options: _roles,
              presentation: v(presentation),
              variant: v(variant),
              searchable: v(searchable),
              footer: below,
              loading: v(loading),
              error: v(error) ? _error : null,
              onChanged: v(enabled) ? (next) => v.set(many, next) : null,
              onCleared: v(clearable)
                  ? () => v.set(many, const <String>{})
                  : null,
            )
          : CSelect<String>(
              label: 'Role',
              placeholder: 'Choose one',
              value: v(one),
              options: _roles,
              presentation: v(presentation),
              variant: v(variant),
              searchable: v(searchable),
              footer: below,
              loading: v(loading),
              error: v(error) ? _error : null,
              onChanged: v(enabled) ? (next) => v.set(one, next) : null,
              onCleared: v(clearable) ? () => v.set(one, null) : null,
            );
    },
    code: (v) => v.write(v(multiple) ? 'CSelect.multiple' : 'CSelect', [
      if (v(multiple)) "label: 'Roles'" else "label: 'Role'",
      if (v(multiple)) 'value: roles' else 'value: role',
      'options: options',
      saves(v(multiple) ? 'roles' : 'role', enabled: v(enabled)),
      if (v(clearable))
        if (v(multiple))
          'onCleared: () => setState(roles.clear)'
        else
          'onCleared: () => setState(() => role = null)',
    ]),
  );
}

const _cities = [
  'Amsterdam',
  'Barcelona',
  'Kyoto',
  'Lisbon',
  'Madrid',
  'Marrakesh',
  'Milan',
  'Oslo',
  'Rome',
];

Playground autocompletePlayground(BuildContext context) {
  final variant = fieldVariantControl();
  const minLength = PlaygroundSlider(
    'Letters before it searches',
    1,
    max: 4,
    param: 'minLength',
  );
  const wait = PlaygroundSlider(
    'Network delay (ms)',
    300,
    max: 2000,
    divisions: 20,
  );
  final icon = PlaygroundToggle.on('Icon', 'leading: const Icon(searchIcon)');
  const clearable = PlaygroundToggle('Clearable', false, param: 'clearable');
  const readOnly = PlaygroundToggle('Read only', false, param: 'readOnly');
  final error = errorControl;
  const enabled = enabledControl;
  return Playground(
    controls: [
      variant,
      minLength,
      wait,
      icon,
      clearable,
      readOnly,
      error,
      enabled,
    ],
    builder: (context, v) => CAutocomplete<String>(
      label: 'City',
      placeholder: 'Try “ma”',
      variant: v(variant),
      minLength: v(minLength).round(),
      leading: v(icon) ? DemoIcon.search.widget : null,
      clearable: v(clearable),
      readOnly: v(readOnly),
      error: v(error) ? _error : null,
      enabled: v(enabled),
      onSearch: (text) async {
        await Future<void>.delayed(Duration(milliseconds: v(wait).round()));
        return [
          for (final city in _cities)
            if (city.toLowerCase().contains(text.toLowerCase()))
              COption(city, value: city),
        ];
      },
      onSelected: (city) => CToast.show(context, city),
    ),
    code: (v) => v.write('CAutocomplete<String>', [
      "label: 'City'",
      'onSearch: api.cities',
      'onSelected: choose',
    ]),
  );
}

Playground switchPlayground(BuildContext context) {
  const on = PlaygroundState('on', true);
  const color = PlaygroundColor();
  final size = sizeControl();
  const label = PlaygroundToggle('Label', true);
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'Messages and mentions'",
  );
  const enabled = interactiveControl;
  return Playground(
    controls: [on, color, size, label, description, enabled],
    builder: (context, v) => CSwitch(
      value: v(on),
      label: v(label) ? 'Notifications' : null,
      semanticLabel: 'Notifications',
      description: v(label) && v(description) ? 'Messages and mentions' : null,
      color: v(color),
      size: v(size),
      onChanged: v(enabled) ? (value) => v.set(on, value) : null,
    ),
    code: (v) => v.write(
      'CSwitch',
      [
        if (v(label))
          "label: 'Notifications'"
        else
          "semanticLabel: 'Notifications'",
        'value: on',
        saves('on', enabled: v(enabled)),
      ],
      of: [color, size, if (v(label)) description],
    ),
  );
}

Playground checkboxPlayground(BuildContext context) {
  const value = PlaygroundState<bool?>('value', null);
  const color = PlaygroundColor();
  const last = PlaygroundToggle('Box at the end', false, param: 'controlLast');
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'Also what is in folders'",
  );
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    controls: [value, color, description, last, error, enabled],
    builder: (context, v) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        CCheckbox(
          value: v(value),
          label: 'Select all',
          description: v(description) ? 'Also what is in folders' : null,
          color: v(color),
          controlLast: v(last),
          error: v(error) ? _error : null,
          onChanged: v(enabled) ? (next) => v.set(value, next) : null,
        ),
        CButton(
          'Check partly',
          size: .sm,
          variant: .ghost,
          onPressed: v(value) == null ? null : () => v.set(value, null),
        ),
      ],
    ),
    code: (v) => v.write('CCheckbox', [
      "label: 'Select all'",
      if (v(value) == null) 'value: null' else 'value: all',
      saves('all', enabled: v(enabled)),
    ]),
  );
}

Playground radioPlayground(BuildContext context) {
  const plan = PlaygroundState<String?>('plan', 'pro');
  const color = PlaygroundColor();
  final axis = axisControl(.vertical);
  final label = PlaygroundToggle.on('Label', "label: 'Plan'", initial: true);
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    controls: [plan, color, axis, label, error, enabled],
    builder: (context, v) => CRadioGroup<String>(
      value: v(plan),
      label: v(label) ? 'Plan' : null,
      axis: v(axis),
      color: v(color),
      error: v(error) ? _error : null,
      onChanged: v(enabled) ? (next) => v.set(plan, next) : null,
      options: const [
        COption('Starter', value: 'starter'),
        COption('Pro', value: 'pro', description: 'For people who ship'),
        COption('Team', value: 'team'),
      ],
    ),
    code: (v) => v.write('CRadioGroup', [
      'value: plan',
      'options: plans',
      saves('plan', enabled: v(enabled)),
    ]),
  );
}

Playground sliderPlayground(BuildContext context) {
  const one = PlaygroundState<double>('one', 40);
  const two = PlaygroundState<(double, double)>('two', (20, 60));
  const range = PlaygroundToggle('Range', false);
  const color = PlaygroundColor();
  const steps = PlaygroundChoice<int?>('Steps', null, {
    'None': null,
    '5': 5,
    '10': 10,
    '20': 20,
  }, param: 'divisions');
  const ticks = PlaygroundToggle('Marks', false);
  final label = PlaygroundToggle.on('Label', "label: 'Price'", initial: true);
  final error = errorControl;
  const enabled = interactiveControl;
  String format(double value) => '€${value.round()}';
  return Playground(
    controls: [one, two, color, steps, range, ticks, label, error, enabled],
    builder: (context, v) => v(range)
        ? CSlider.range(
            value: v(two),
            max: 100,
            divisions: v(steps),
            ticks: v(ticks) && v(steps) != null,
            label: v(label) ? 'Price' : null,
            semanticLabel: 'Price',
            color: v(color),
            format: format,
            error: v(error) ? _error : null,
            onChanged: v(enabled) ? (next) => v.set(two, next) : null,
          )
        : CSlider(
            value: v(one),
            max: 100,
            divisions: v(steps),
            ticks: v(ticks) && v(steps) != null,
            label: v(label) ? 'Price' : null,
            semanticLabel: 'Price',
            color: v(color),
            format: format,
            error: v(error) ? _error : null,
            onChanged: v(enabled) ? (next) => v.set(one, next) : null,
          ),
    code: (v) => v.write(v(range) ? 'CSlider.range' : 'CSlider', [
      'value: price',
      'max: 100',
      if (v(ticks) && v(steps) != null) 'ticks: true',
      r"format: (value) => '€${value.round()}'",
      saves('price', enabled: v(enabled)),
    ]),
  );
}

Playground toggleGroupPlayground(BuildContext context) {
  const value = PlaygroundState<Set<String>>('value', {'Starred'});
  const single = PlaygroundToggle('At most one', false);
  final variant = playgroundEnum<CToggleGroupVariant>(
    'Variant',
    CToggleGroupVariant.values,
    .ghost,
    param: 'variant',
  );
  const color = PlaygroundColor();
  final size = sizeControl();
  final axis = axisControl();
  const compact = PlaygroundToggle('Only icons', false, param: 'compact');
  const enabled = interactiveControl;
  final options = [
    for (final (label, icon) in const [
      ('Starred', DemoIcon.star),
      ('Liked', DemoIcon.heart),
      ('Alerts', DemoIcon.bell),
    ])
      COption(label, value: label, leading: icon.widget),
  ];
  return Playground(
    controls: [value, variant, size, color, axis, single, compact, enabled],
    builder: (context, v) => v(single)
        ? CToggleGroup<String>.single(
            semanticLabel: 'Filters',
            value: v(value).firstOrNull,
            options: options,
            variant: v(variant),
            size: v(size),
            color: v(color),
            axis: v(axis),
            compact: v(compact),
            onChanged: v(enabled) ? (next) => v.set(value, {?next}) : null,
          )
        : CToggleGroup<String>(
            semanticLabel: 'Filters',
            value: v(value),
            options: options,
            variant: v(variant),
            size: v(size),
            color: v(color),
            axis: v(axis),
            compact: v(compact),
            onChanged: v(enabled) ? (next) => v.set(value, next) : null,
          ),
    code: (v) => v.write(v(single) ? 'CToggleGroup.single' : 'CToggleGroup', [
      if (v(single)) 'value: filter' else 'value: filters',
      'options: options',
      saves(v(single) ? 'filter' : 'filters', enabled: v(enabled)),
    ]),
  );
}

Playground chipGroupPlayground(BuildContext context) {
  const value = PlaygroundState<Set<String>>('value', {'Design'});
  const multiple = PlaygroundToggle('Multiple', false);
  const max = PlaygroundSlider('Max, for multiple', 3, min: 1, max: 6);
  final variant = variantControl(.soft);
  const color = PlaygroundColor();
  final size = sizeControl();
  final layout = playgroundEnum<CChipGroupLayout>(
    'Layout',
    CChipGroupLayout.values,
    .wrap,
    param: 'layout',
  );
  const loading = PlaygroundToggle('Loading', false, param: 'loading');
  final error = errorControl;
  const enabled = interactiveControl;
  const options = [
    COption('Design', value: 'Design'),
    COption('Engineering', value: 'Engineering'),
    COption('Marketing', value: 'Marketing'),
    COption('Operations', value: 'Operations'),
    COption('Support', value: 'Support'),
    COption('Finance', value: 'Finance'),
  ];
  return Playground(
    controls: [
      value,
      variant,
      color,
      size,
      layout,
      max,
      multiple,
      loading,
      error,
      enabled,
    ],
    builder: (context, v) => v(multiple)
        ? CChipGroup<String>.multiple(
            label: 'Teams',
            value: v(value),
            max: v(max).round(),
            options: options,
            variant: v(variant),
            color: v(color),
            size: v(size),
            layout: v(layout),
            loading: v(loading),
            error: v(error) ? _error : null,
            onChanged: v(enabled) ? (next) => v.set(value, next) : null,
          )
        : CChipGroup<String>(
            label: 'Team',
            value: v(value).firstOrNull,
            options: options,
            variant: v(variant),
            color: v(color),
            size: v(size),
            layout: v(layout),
            loading: v(loading),
            error: v(error) ? _error : null,
            onChanged: v(enabled) ? (next) => v.set(value, {next}) : null,
          ),
    code: (v) => v.write(v(multiple) ? 'CChipGroup.multiple' : 'CChipGroup', [
      if (v(multiple)) ...[
        "label: 'Teams'",
        'value: teams',
        'max: ${v(max).round()}',
      ] else ...[
        "label: 'Team'",
        'value: team',
      ],
      'options: options',
      saves(v(multiple) ? 'teams' : 'team', enabled: v(enabled)),
    ]),
  );
}

Playground chipInputPlayground(BuildContext context) {
  const tags = PlaygroundState<List<String>>('tags', ['Design', 'Flutter']);
  final variant = fieldVariantControl();
  const max = PlaygroundSlider(
    'Max',
    5,
    min: 1,
    max: 10,
    param: 'max',
    omit: 0,
  );
  const inline = PlaygroundToggle('Inside the field', false, param: 'inline');
  const clearable = PlaygroundToggle('Clearable', false, param: 'clearable');
  const blur = PlaygroundToggle(
    'Add when leaving',
    false,
    param: 'commitOnBlur',
  );
  const twice = PlaygroundToggle(
    'Allow the same twice',
    false,
    param: 'allowDuplicates',
  );
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    controls: [
      tags,
      variant,
      max,
      inline,
      clearable,
      blur,
      twice,
      error,
      enabled,
    ],
    builder: (context, v) => CChipInput(
      label: 'Topics',
      placeholder: 'Add a topic',
      value: v(tags),
      variant: v(variant),
      max: v(max).round(),
      inline: v(inline),
      clearable: v(clearable),
      commitOnBlur: v(blur),
      allowDuplicates: v(twice),
      error: v(error) ? _error : null,
      onDuplicate: (tag) => CToast.show(context, '$tag is there already'),
      onChanged: v(enabled) ? (next) => v.set(tags, next) : null,
    ),
    code: (v) => v.write('CChipInput', [
      "label: 'Topics'",
      'value: topics',
      saves('topics', enabled: v(enabled)),
    ]),
  );
}

Playground colorPickerPlayground(BuildContext context) {
  const color = PlaygroundState('color', Color(0xFF7654DF));
  const height = PlaygroundSlider(
    'Height of the plane',
    160,
    min: 80,
    max: 240,
    divisions: 16,
  );
  const alpha = PlaygroundToggle('Opacity', false, param: 'showAlpha');
  const hex = PlaygroundToggle('Hex field', true, param: 'showHex');
  final swatches = PlaygroundToggle.on(
    'Presets',
    'swatches: const [Color(0xFF2563EB), Color(0xFF16A34A)]',
  );
  final label = PlaygroundToggle.on('Label', "label: 'Brand color'");
  const enabled = interactiveControl;
  return Playground(
    maxWidth: 360,
    controls: [color, height, alpha, hex, swatches, label, enabled],
    builder: (context, v) => CColorPicker(
      value: v(color),
      showAlpha: v(alpha),
      showHex: v(hex),
      label: v(label) ? 'Brand color' : null,
      swatches: v(swatches)
          ? const [Color(0xFF2563EB), Color(0xFF16A34A)]
          : const [],
      style: .new(planeHeight: v(height)),
      onChanged: v(enabled) ? (next) => v.set(color, next) : null,
    ),
    code: (v) => v.write('CColorPicker', [
      'value: color',
      'style: const .new(planeHeight: ${playgroundNumber(v(height))})',
      saves('color', enabled: v(enabled)),
    ]),
  );
}

Playground formPlayground(BuildContext context) {
  const minLength = PlaygroundSlider('Shortest name', 3, min: 1, max: 10);
  const fails = PlaygroundToggle('The server fails', false);
  const terms = PlaygroundState('terms', false);
  return Playground(
    maxWidth: 360,
    controls: const [minLength, fails, terms],
    builder: (context, v) => CForm(
      onSubmit: () async {
        await Future<void>.delayed(const Duration(seconds: 1));
        if (!context.mounted) return;
        v(fails)
            ? CToast.show(context, "Couldn't save", color: .danger)
            : CToast.show(context, 'Saved', color: .success);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CTextField(
            label: 'Name',
            validator: CValidators.all([
              CValidators.required(),
              CValidators.minLength(v(minLength).round()),
            ]),
          ),
          CCheckbox(
            label: 'I agree to the terms',
            value: v(terms),
            validator: CValidators.required('Agree to go on'),
            onChanged: (value) => v.set(terms, value),
          ),
          const CButton.submit('Save'),
        ],
      ),
    ),
    code: (v) =>
        '''
CForm(
  onSubmit: save,
  child: Column(
    spacing: 16,
    children: [
      CTextField(
        label: 'Name',
        validator: CValidators.all([
          CValidators.required(),
          CValidators.minLength(${v(minLength).round()}),
        ]),
        onChanged: (value) => name = value,
      ),
      CCheckbox(
        label: 'I agree to the terms',
        value: terms,
        validator: CValidators.required('Agree to go on'),
        onChanged: (value) => setState(() => terms = value),
      ),
      const CButton.submit('Save'),
    ],
  ),
)''',
  );
}

Playground calendarPlayground(BuildContext context) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = PlaygroundState<DateTime?>('day', today);
  const dates = PlaygroundState<CDateRange?>('dates', null);
  const range = PlaygroundToggle('Range', false);
  final future = PlaygroundToggle.on('From today', 'firstDate: DateTime.now()');
  final weekdays = PlaygroundToggle.on(
    'Only weekdays',
    'isUnavailable: (day) => day.weekday > DateTime.friday',
  );
  const enabled = interactiveControl;
  bool weekend(DateTime day) => day.weekday > DateTime.friday;
  return Playground(
    maxWidth: 360,
    controls: [day, dates, range, future, weekdays, enabled],
    builder: (context, v) => v(range)
        ? CCalendar.range(
            value: v(dates),
            firstDate: v(future) ? today : null,
            isUnavailable: v(weekdays) ? weekend : null,
            onChanged: v(enabled) ? (next) => v.set(dates, next) : null,
          )
        : CCalendar(
            value: v(day),
            firstDate: v(future) ? today : null,
            isUnavailable: v(weekdays) ? weekend : null,
            onChanged: v(enabled) ? (next) => v.set(day, next) : null,
          ),
    code: (v) => v.write(v(range) ? 'CCalendar.range' : 'CCalendar', [
      if (v(range)) 'value: dates' else 'value: day',
      saves(v(range) ? 'dates' : 'day', enabled: v(enabled)),
    ]),
  );
}

Playground dateFieldPlayground(BuildContext context) {
  const day = PlaygroundState<DateTime?>('day', null);
  const dates = PlaygroundState<CDateRange?>('dates', null);
  const kind = PlaygroundChoice('Kind', 'Day', {
    'Day': 'Day',
    'With time': 'With time',
    'Range': 'Range',
  });
  final variant = fieldVariantControl();
  final presentation = presentationControl();
  const clearable = PlaygroundToggle('Clearable', false);
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    maxWidth: 360,
    controls: [
      day,
      dates,
      kind,
      variant,
      presentation,
      clearable,
      error,
      enabled,
    ],
    builder: (context, v) => v(kind) == 'Range'
        ? CDateField.range(
            label: 'Vacation',
            placeholder: 'Choose your dates',
            value: v(dates),
            variant: v(variant),
            presentation: v(presentation),
            error: v(error) ? _error : null,
            onCleared: v(clearable) ? () => v.set(dates, null) : null,
            onChanged: v(enabled) ? (next) => v.set(dates, next) : null,
          )
        : CDateField(
            label: 'Starts',
            placeholder: 'Choose a day',
            time: v(kind) == 'With time',
            value: v(day),
            variant: v(variant),
            presentation: v(presentation),
            error: v(error) ? _error : null,
            onCleared: v(clearable) ? () => v.set(day, null) : null,
            onChanged: v(enabled) ? (next) => v.set(day, next) : null,
          ),
    code: (v) {
      final range = v(kind) == 'Range';
      final name = range ? 'dates' : 'start';
      return v.write(range ? 'CDateField.range' : 'CDateField', [
        if (range) "label: 'Vacation'" else "label: 'Starts'",
        'value: $name',
        if (v(kind) == 'With time') 'time: true',
        saves(name, enabled: v(enabled)),
        if (v(clearable)) 'onCleared: () => setState(() => $name = null)',
      ]);
    },
  );
}

Playground timeFieldPlayground(BuildContext context) {
  const time = PlaygroundState<CTime?>('time', CTime(9, 30));
  const step = PlaygroundChoice(
    'Minutes in steps of',
    5,
    {'1': 1, '5': 5, '15': 15, '30': 30},
    param: 'minuteStep',
    omit: 1,
  );
  final variant = fieldVariantControl();
  final presentation = presentationControl();
  const hours = PlaygroundChoice<bool?>('Clock', null, {
    'Device': null,
    '12 h': false,
    '24 h': true,
  }, param: 'use24HourFormat');
  final limits = PlaygroundToggle.on(
    'Only 9 to 18',
    'min: const CTime(9),\nmax: const CTime(18)',
  );
  const clearable = PlaygroundToggle('Clearable', false);
  final error = errorControl;
  const enabled = interactiveControl;
  return Playground(
    maxWidth: 360,
    controls: [
      time,
      step,
      variant,
      presentation,
      hours,
      limits,
      clearable,
      error,
      enabled,
    ],
    builder: (context, v) => CTimeField(
      label: 'Reminder',
      placeholder: 'Choose a time',
      value: v(time),
      minuteStep: v(step),
      variant: v(variant),
      presentation: v(presentation),
      use24HourFormat: v(hours),
      min: v(limits) ? const CTime(9) : null,
      max: v(limits) ? const CTime(18) : null,
      error: v(error) ? _error : null,
      onCleared: v(clearable) ? () => v.set(time, null) : null,
      onChanged: v(enabled) ? (next) => v.set(time, next) : null,
    ),
    code: (v) => v.write('CTimeField', [
      "label: 'Reminder'",
      'value: reminder',
      saves('reminder', enabled: v(enabled)),
      if (v(clearable)) 'onCleared: () => setState(() => reminder = null)',
    ]),
  );
}
