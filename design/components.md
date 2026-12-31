# Camber components, v2

Status: the proposal the components were built from, 2026-12-31. The [docs](../apps/site/content/docs) have the final signatures, and [api-v2.md](api-v2.md) says what changed.

The signatures and code below are taken from files that compile.

## The map

**Bold** is new. Everything else exists today and moves to the new API.

| Group | Components |
|---|---|
| App | **App**, scaffold, app bar, navigation bar, pages |
| Actions | Button, **toggle group** |
| Text input | Text field, number field, code field |
| Choices | Select, **multi-select**, **autocomplete**, checkbox, switch, radio, slider, **range slider** |
| Dates | Date field, **time field**, calendar |
| Forms | **Form**, **validators** |
| Overlays | Dialog, **confirm**, bottom sheet, **drawer**, toast, menu, **context menu**, popover, tooltip |
| Navigation | Tabs, **swipeable tab pages**, **sidebar**, **breadcrumb**, **pagination**, **stepper** |
| Content | Card, list, swipe actions, **table**, **tree**, accordion, **carousel**, avatar, badge, chip, separator |
| Status | Alert, progress, spinner, skeleton, pull to refresh, **empty state** |
| Building blocks | Pressable, **surface**, **popup**, **field frame**, **spring** (the last three exist, but are private today) |

## What they all share

- **The first text is a plain string:** `CButton('Save')`, `CListItem('Profile')`, `CChip('New')`, `CTab('Home', value: …)`.
- **Optional text is named:** `label`, `description`, `error`, `placeholder`.
- **Values are yours:** `value` and `onChanged`. Without `onChanged` or `onPressed`, a control is disabled. Cards, rows and chips without `onPressed` are just content.
- **`color` is meaning, `size` is `.sm .md .lg`, `style` is everything else.**
- **Everything you choose from is a `COption`:** select, multi-select, radio, toggle group and autocomplete.
- **A mode with another kind of value is a named constructor:** `.range`, `.multiple`.
- **Overlays open with `show`** and take the context first.
- **Focus and screen readers:** anything interactive also takes `focusNode`, `autofocus` and `semanticLabel`. Less common parameters that exist today, such as the sheet's `grabber`, stay. Both are left out below to keep it short.

## Styling: three things to learn

Most components are a few drawn boxes: a switch is a track and a thumb, a menu is a panel and items. So there are only three kinds of style.

| | What it is | Example |
|---|---|---|
| **Component style** | Names the parts of one component. | `CSwitchStyle(track: …, thumb: …)` |
| **`CPartStyle`** | One box, the same type everywhere. | `.new(background: .accent, radius: .full)` |
| **`CStateStyle`** | What changes in a state, the same type everywhere. | `selected: .new(background: .success)` |

```dart
CPartStyle({
  CColor? background, CColor? foreground, CBorder? border, CShadow? shadow,
  CRadius? radius, EdgeInsetsGeometry? padding, Size? size, TextStyle? text,
  CStateStyle? hovered, CStateStyle? focused, CStateStyle? pressed,
  CStateStyle? selected, CStateStyle? disabled,
})
CStateStyle({
  CColor? color, CColor? background, CColor? foreground, CBorder? border,
  CShadow? shadow, double? opacity, double? scale,
})
```

A component that is a single box, such as a button or a card, has these properties directly on its style.

One widget, `CSurface`, draws every part. That is why every part supports every property and every state, including in your own components. Text colors come from `foreground`, so a `TextStyle` only sets the font.

Two styles are shared on purpose. `CFieldStyle` changes every field at once, and `CMenuStyle` changes every menu, including the one inside a select. To change only selects, use `CSelectStyle(field: …, menu: …)`.

## The theme

```dart
CThemeData({
  // Colors. Hover, soft and text colors are derived from these.
  CColor? accent, CColor? neutral, CColor? success, CColor? warning, CColor? danger,
  CColor? background, CColor? surface, CColor? overlay, CColor? field,
  CColor? foreground, CColor? muted, CColor? border,

  // Shape and feel
  double? radius, CDensity? density, CShadows? shadows, CMotion? motion,

  // Text and icons
  String? font, String? headingFont, String? codeFont, CTypography? typography, CIcons? icons,

  // Only in one mode
  CThemeData? light, CThemeData? dark, CThemeData? highContrast,

  List<CStyle> styles, List<Object> extensions,
})
```

Change one value and the whole app follows. `density` is `.compact`, `.regular` or `.comfortable`, and `motion` is `.standard`, `.calm`, `.lively`, `.none` or your own (see Motion below).

In your own widgets, read the current values with `context.colors.accent` and `context.text.xl`. Switch modes with `context.themeMode = .dark`.

## Motion

Implemented. Three types, from one movement to the whole app:

```dart
CSpring(ms: 300, bounce: .3)                // one movement. Also CSpring.curve(Curves.easeOut)
CTransition(opacity: 0, scale: .8)          // how something arrives: its look before it is there
CMotion(pop: .new(ms: 600, bounce: .4))     // the whole app
```

- `CSpring.press`, `.move` and `.pop` are the theme's three movements, like `.accent` is its color.
- `CTransition` has `opacity`, `scale`, `offset`, `turns`, `blur` and `spring`, and `.custom(builder)` for anything else. Pages, dialogs, menus and `CReveal` all take it.
- `CMotion` has `press`, `move`, `pop`, `page`, `dialog`, `menu` and `speed`.
- Reduced motion on the device always wins.

## A page

Implemented. The scaffold owns bars, scrolling, safe areas, the keyboard, padding and spacing, so a page is a title and its content:

```dart
CScaffold(title: 'New event', footer: create, children: [name, place, const Spacer(), hint])
```

| You write | You get |
|---|---|
| `children` | Fills the screen when short, so `Expanded` and `Spacer` work. Scrolls when long. |
| `title` | Large on the first page and folds while scrolling. Compact, with a back button, on the next ones. |
| `footer`, `floating`, `bottomBar` | Content scrolls behind them. They animate in and out. The footer rides on the keyboard, and a focused field is never hidden behind it. |
| `CScaffold.slivers` | Pinned slivers stop below the app bar. |

## A brand

```dart
abstract final class Brand {
  static const crust = CColor.adaptive(light: .new(0xFFB45309), dark: .new(0xFFE59A4B));
  static const cream = CColor.adaptive(light: .new(0xFFFAF6F0), dark: .new(0xFF1A1410));
  static const promo = CButtonStyle(color: .violet, radius: .full, pressed: .new(scale: .95));
}

const bakery = CThemeData(
  accent: Brand.crust,
  background: Brand.cream,
  radius: 8,
  density: .comfortable,
  headingFont: 'Fraunces',
  motion: .lively,
  dark: .new(shadows: .new(surface: .none)),
  styles: [
    CButtonStyle(radius: .full, sizes: {.lg: .new(height: 60)}, variants: {.outline: .new(border: .new(.accent, width: 2))}),
    CFieldStyle(radius: .sm, focused: .new(border: .new(.accent, width: 2))),
    CSwitchStyle(track: .new(selected: .new(background: .success)), thumb: .new(radius: .sm)),
    CMenuStyle(item: .new(hovered: .new(background: .accent, foreground: .white))),
    CCalendarStyle(day: .new(radius: .full, selected: .new(background: .accent)), today: .new(border: .new(.accent))),
    PriceTagStyle(tag: .new(background: .success)),
  ],
);
```

## Your own component

It gets the theme, nested themes, every state, and `styles:` in the app theme, like the built-in ones.

```dart
class PriceTagStyle extends CStyle<PriceTagStyle> {
  const new({this.tag});
  final CPartStyle? tag;
  @override
  PriceTagStyle merge(PriceTagStyle closer) => .new(tag: .merge(tag, closer.tag));
  @override
  List<Object?> get props => [tag];
}

class PriceTag extends StatelessWidget {
  const new(this.price, {this.onPressed, this.style, super.key});
  final String price;
  final VoidCallback? onPressed;
  final PriceTagStyle? style;

  @override
  Widget build(BuildContext context) {
    const defaults = PriceTagStyle(tag: .new(background: .accent, radius: .sm, padding: .all(8)));
    final style = CTheme.style(context, defaults, this.style);
    return CPressable(
      onPressed: onPressed,
      builder: (context, state) => CSurface(style: style.tag!, state: state, child: Text(price)),
    );
  }
}
```

## Real screens

### Sign in

```dart
class SignInPage extends StatefulWidget {
  const new({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  String email = '', password = '';
  String? error;

  Future<void> signIn() async {
    final problem = await api.signIn(email, password);
    if (mounted) setState(() => error = problem);
  }

  @override
  Widget build(BuildContext context) => CScaffold(
    align: .center,
    children: [
      CCard(
        title: 'Welcome back',
        description: 'Sign in to continue.',
        child: CForm(
          onSubmit: signIn,
          child: Column(
            spacing: 16,
            children: [
              CTextField(label: 'Email', validator: CValidators.email(), onChanged: (v) => email = v),
              CTextField.password(error: error, validator: CValidators.minLength(8), onChanged: (v) => password = v),
              const CButton.submit('Sign in'),
            ],
          ),
        ),
      ),
    ],
  );
}
```

### Settings

```dart
class SettingsPage extends StatefulWidget {
  const new({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool push = true;
  String language = 'en';
  CTime? reminder = const CTime(9);

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Settings',
    children: [
      CTabs<CThemeMode>(
        value: context.themeMode,
        onChanged: (mode) => context.themeMode = mode,
        tabs: const [CTab('System', value: .system), CTab('Light', value: .light), CTab('Dark', value: .dark)],
      ),
      CList(
        header: 'Notifications',
        children: [
          CListItem('Push alerts', trailing: CSwitch(value: push, onChanged: (v) => setState(() => push = v))),
          CListItem('Sign out', color: .danger, onPressed: signOut),
        ],
      ),
      CSelect(
        label: 'Language',
        value: language,
        onChanged: (v) => setState(() => language = v),
        options: const [COption('English', value: 'en'), COption('العربية', value: 'ar')],
      ),
      CTimeField(label: 'Daily reminder', value: reminder, onChanged: (v) => setState(() => reminder = v)),
    ],
  );

  Future<void> signOut() async {
    if (await CDialog.confirm(context, title: 'Sign out?', confirm: 'Sign out', color: .danger)) {
      if (mounted) CToast.show(context, 'Signed out');
    }
  }
}
```

### Orders

```dart
class OrdersPage extends StatelessWidget {
  const new(this.orders, {super.key});
  final List<Order> orders;

  @override
  Widget build(BuildContext context) => CTable<Order>(
    rows: orders,
    empty: const CEmpty('No orders yet', description: 'They show up here.'),
    columns: [
      CColumn('Order', cell: (order) => Text(order.id), sortBy: (order) => order.id),
      CColumn('Customer', cell: (order) => Text(order.customer)),
      CColumn('Status', cell: (order) => order.shipped ? const CChip('Shipped', color: .success) : const CChip('Pending', color: .warning)),
      CColumn('', align: .end, cell: (order) => CMenu(
        items: [
          CMenuItem('Edit', onPressed: () {}),
          const CMenuSeparator(),
          CMenuItem('Delete', color: .danger, onPressed: () => delete(context, order)),
        ],
        builder: (context, menu) => CButton.icon(more, label: 'Actions', onPressed: menu.toggle),
      )),
    ],
  );

  Future<void> delete(BuildContext context, Order order) async {
    final toast = CToast.show(context, 'Deleting…', loading: true, duration: null);
    await api.delete(order);
    toast.update('Deleted', color: .success);
  }
}
```

# Every component

## App

### App and pages

```dart
CApp({
  required Widget home, CThemeData? theme, CThemeMode mode = .system,
  ValueChanged<CThemeMode>? onModeChanged, String title = '', Locale? locale,
  Iterable<Locale> supportedLocales = const [Locale('en')],
  Iterable<LocalizationsDelegate<dynamic>> localizationsDelegates = const [],
})
CApp.router({
  required RouterConfig<Object> routerConfig, CThemeData? theme,
  CThemeMode mode = .system, ValueChanged<CThemeMode>? onModeChanged,
  String title = '',
})
CScaffold({
  required List<Widget> children, MainAxisAlignment align = .start, …shared,
})
CScaffold.list({
  required int itemCount, required NullableIndexedWidgetBuilder itemBuilder,
  Widget? empty, …shared,
})
CScaffold.slivers({required List<Widget> slivers, …shared})
CScaffold.custom({required Widget child, …shared})   // no scrolling, no padding
// shared:
  String? title, Widget? leading, List<Widget> actions = const [], CAppBar? appBar,
  Widget? bottomBar, Widget? footer, Widget? floating,
  Future<void> Function()? onRefresh, ScrollController? controller,
  EdgeInsetsGeometry? padding, double? spacing, bool hideBarsOnScroll = false,
  CScaffoldStyle? style,
CBleed({required Widget child})                       // ignores the side padding
CAppBar(String title, {
  Widget? leading, List<Widget> actions = const [], CTitleSize size = .auto,
  Widget? bottom, Widget? cover, double coverHeight = 280, CAppBarStyle? style,
})
CAppBar.custom({required Widget child, …})
CAppBar.sliver(String title, {…})                     // for your own CustomScrollView
CNavigationBar<T>({
  required T value, required ValueChanged<T> onChanged,
  required List<CDestination<T>> destinations, CNavigationBarStyle? style,
})
CDestination<T>(String label, {
  required T value, required Widget icon, Widget? selectedIcon, int? badge,
})
CPageRoute.to(Widget page, {CTransition? transition}) → Route<T>
```

Options: `CTransition` (.adaptive .slide .rise .fade .zoom .none, or your own), `CTitleSize` (.auto .large .compact)

<details><summary>Styles</summary>

```dart
CScaffoldStyle({
  CColor? background, EdgeInsetsGeometry? padding, double? spacing,
  double? maxWidth, CSpring? motion,
})
CAppBarStyle({CPartStyle? bar, TextStyle? title, TextStyle? largeTitle})
CNavigationBarStyle({CPartStyle? bar, CPartStyle? item, CPartStyle? indicator})
```
</details>


## Actions

### Buttons

```dart
CButton(String label, {
  required FutureOr<void> Function()? onPressed, CButtonVariant variant = .filled,
  CColor? color, CSize size = .md, Widget? leading, Widget? trailing, bool? loading,
  bool expand = false, CButtonStyle? style,
})
CButton.icon(Widget icon, {
  required String label, required FutureOr<void> Function()? onPressed,
  CButtonVariant variant = .ghost, CColor? color, CSize size = .md,
  CButtonStyle? style,
})
CButton.submit(String label, {
  CButtonVariant variant = .filled, CColor? color, CSize size = .md,
  bool expand = true, CButtonStyle? style,
})
CButton.custom({
  required Widget child, required FutureOr<void> Function()? onPressed,
  CButtonVariant variant = .filled, CColor? color, CSize size = .md,
  CButtonStyle? style,
})
CToggleGroup<T>({
  required Set<T> value, required ValueChanged<Set<T>> onChanged,
  required List<COption<T>> options, CSize size = .md, CToggleGroupStyle? style,
})
```

Options: `CButtonVariant` (.filled .soft .outline .ghost)

<details><summary>Styles</summary>

```dart
CButtonStyle({
  CColor? color, CColor? background, CColor? foreground, CBorder? border,
  CShadow? shadow, CRadius? radius, double? height, EdgeInsetsGeometry? padding,
  double? gap, double? iconSize, TextStyle? text, CStateStyle? hovered,
  CStateStyle? focused, CStateStyle? pressed, CStateStyle? disabled,
  Map<CSize, CButtonStyle>? sizes, Map<CButtonVariant, CButtonStyle>? variants,
})
CToggleGroupStyle({CPartStyle? group, CPartStyle? item})
```
</details>


## Inputs

### Text

```dart
CTextField({
  String? label, String? description, String? error, String? placeholder,
  TextEditingController? controller, String? initialValue,
  ValueChanged<String>? onChanged, ValueChanged<String>? onSubmitted,
  FormFieldValidator<String>? validator, Widget? leading, Widget? trailing,
  bool clearable = false, CFieldVariant variant = .surface, bool enabled = true,
  bool readOnly = false, int? minLines, int? maxLines = 1, int? maxLength,
  TextInputType? keyboardType, CFieldStyle? style,
})
CTextField.password({
  String? label = 'Password', String? error, ValueChanged<String>? onChanged,
  FormFieldValidator<String>? validator, CFieldStyle? style,
})
CTextField.search({
  String? placeholder = 'Search', ValueChanged<String>? onChanged, CFieldStyle? style,
})
COtpField({
  int length = 6, int? groupLength, String? label, String? error,
  ValueChanged<String>? onChanged, ValueChanged<String>? onCompleted,
  bool obscureText = false, COtpFieldStyle? style,
})
CNumberField<T>({
  required T? value, required ValueChanged<T?>? onChanged, num? min, num? max,
  num step = 1, int decimals = 0, String? label, String? description, String? error,
  FormFieldValidator<T>? validator, bool compact = false, CNumberFieldStyle? style,
})
```

Options: `CFieldVariant` (.surface .inset .outline)

<details><summary>Styles</summary>

```dart
CFieldStyle({
  CColor? background, CColor? foreground, CColor? placeholder, CBorder? border,
  CShadow? shadow, CRadius? radius, double? height, EdgeInsetsGeometry? padding,
  TextStyle? text, TextStyle? label, CStateStyle? hovered, CStateStyle? focused,
  CStateStyle? disabled, CStateStyle? error, Map<CFieldVariant, CFieldStyle>? variants,
})
COtpFieldStyle({CPartStyle? cell, double? gap})
CNumberFieldStyle({CFieldStyle? field, CPartStyle? button})
```
</details>

### Choices

```dart
COption<T>(String label, {
  required T value, String? description, Widget? leading, bool enabled = true,
})
CSelect<T>({
  required T? value, required ValueChanged<T>? onChanged,
  required List<COption<T>> options, String? label, String? description, String? error,
  String? placeholder, FormFieldValidator<T>? validator, bool searchable = false,
  Future<List<COption<T>>> Function(String query)? onSearch, Widget? footer,
  VoidCallback? onCleared, CPresentation presentation = .adaptive,
  CFieldVariant variant = .surface, Widget? leading, CSelectStyle? style,
})
CSelect.multiple({
  required Set<T> value, required ValueChanged<Set<T>>? onChanged,
  required List<COption<T>> options, String? label, String? placeholder, String? error,
  bool searchable = false, int? max, CSelectStyle? style,
})
CAutocomplete<T>({
  required FutureOr<List<COption<T>>> Function(String query) onSearch,
  required ValueChanged<T> onSelected, String? label, String? placeholder,
  String? error, ValueChanged<String>? onChanged, CSelectStyle? style,
})
CCheckbox({
  required bool? value, required ValueChanged<bool>? onChanged, String? label,
  String? description, String? error, FormFieldValidator<bool>? validator,
  CColor? color, CCheckboxStyle? style,
})
CCheckbox.custom({
  required Widget child, required bool? value, required ValueChanged<bool>? onChanged,
  String? error, FormFieldValidator<bool>? validator, CCheckboxStyle? style,
})
CSwitch({
  required bool value, required ValueChanged<bool>? onChanged, String? label,
  String? description, CColor? color, CSwitchStyle? style,
})
CRadioGroup<T>({
  required T? value, required ValueChanged<T>? onChanged,
  required List<COption<T>> options, String? label, String? error,
  FormFieldValidator<T>? validator, CColor? color, CRadioGroupStyle? style,
})
CRadioGroup.custom({
  required Widget child, required T? value, required ValueChanged<T>? onChanged,
})
CRadio<T>({required T value, String? label})
CSlider({
  required double value, required ValueChanged<double>? onChanged, double min = 0,
  double max = 1, int? divisions, ValueChanged<double>? onChangeEnd, String? label,
  String Function(double value)? format, CColor? color, CSliderStyle? style,
})
CSlider.range({
  required (double, double) value, required ValueChanged<(double, double)>? onChanged,
  double min = 0, double max = 1, int? divisions, String? label, CSliderStyle? style,
})
```

Options: `CPresentation` (.adaptive .menu .sheet)

<details><summary>Styles</summary>

```dart
CSelectStyle({CFieldStyle? field, CMenuStyle? menu, CPartStyle? tag})
CCheckboxStyle({CPartStyle? box, CColor? check, TextStyle? label})
CSwitchStyle({CPartStyle? track, CPartStyle? thumb, TextStyle? label})
CRadioGroupStyle({CPartStyle? circle, CColor? dot, TextStyle? label, double? gap})
CSliderStyle({CPartStyle? track, CPartStyle? fill, CPartStyle? thumb})
```
</details>

### Dates and times

```dart
CTime(int hour, [int minute = 0])
CDateField({
  required DateTime? value, required ValueChanged<DateTime>? onChanged,
  DateTime? firstDate, DateTime? lastDate, bool Function(DateTime day)? isUnavailable,
  bool time = false, String? label, String? placeholder, String? error,
  FormFieldValidator<DateTime>? validator, CDateFieldStyle? style,
})
CDateField.range({
  required CDateRange? value, required ValueChanged<CDateRange>? onChanged,
  DateTime? firstDate, DateTime? lastDate, String? label, String? placeholder,
  String? error, CDateFieldStyle? style,
})
CTimeField({
  required CTime? value, required ValueChanged<CTime>? onChanged, CTime? min,
  CTime? max, int minuteStep = 1, String? label, String? placeholder, String? error,
  FormFieldValidator<CTime>? validator, CDateFieldStyle? style,
})
CCalendar({
  required DateTime? value, required ValueChanged<DateTime>? onChanged,
  DateTime? firstDate, DateTime? lastDate, bool Function(DateTime day)? isUnavailable,
  CCalendarStyle? style,
})
CCalendar.range({
  required CDateRange? value, required ValueChanged<CDateRange>? onChanged,
  DateTime? firstDate, DateTime? lastDate, CCalendarStyle? style,
})
```

<details><summary>Styles</summary>

```dart
CDateFieldStyle({CFieldStyle? field, CCalendarStyle? calendar})
CCalendarStyle({
  CPartStyle? day, CPartStyle? today, CPartStyle? range, TextStyle? header,
  TextStyle? weekday,
})
```
</details>

### Forms

```dart
CForm({
  required FutureOr<void> Function() onSubmit, required Widget child,
  CFormController? controller,
})
CFormField<T>({
  required T? value,
  required Widget Function(BuildContext context, String? error) builder,
  FormFieldValidator<T>? validator,
})
CValidators.required([String? message]) → FormFieldValidator<T>
CValidators.email([String? message]) → FormFieldValidator<String>
CValidators.minLength(int length, [String? message]) → FormFieldValidator<String>
CValidators.pattern(RegExp pattern, String message) → FormFieldValidator<String>
CValidators.all(List<FormFieldValidator<T>> validators) → FormFieldValidator<T>
```


## Overlays

### Dialogs, sheets and toasts

```dart
CDialog({
  String? title, String? description, Widget? child, List<Widget> actions = const [],
  CDialogStyle? style,
})
CDialog.show(BuildContext context, {
  required WidgetBuilder builder, bool dismissible = true,
}) → Future<T?>
CDialog.confirm(BuildContext context, {
  required String title, String? description, String? confirm, String? cancel,
  CColor? color,
}) → Future<bool>
CSheet({
  String? title, String? description, Widget? leading, Widget? child,
  List<Widget> actions = const [], bool closeButton = false, bool childScrolls = false,
  CSheetStyle? style,
})
CSheet.show(BuildContext context, {
  required WidgetBuilder builder, List<CDetent> detents = const [.fit],
  CSheetVariant variant = .attached, CSheetBarrier barrier = .dim,
  bool dismissible = true, CSheetController? controller,
}) → Future<T?>
CSheetController.of(BuildContext context) → CSheetController
CDrawer({required Widget child, String? title, CDrawerStyle? style})
CDrawer.show(BuildContext context, {
  required WidgetBuilder builder, CSide side = .start, bool dismissible = true,
}) → Future<T?>
CToast.show(BuildContext context, String title, {
  String? description, CColor? color, Widget? leading, bool loading = false,
  CToastAction? action, Duration? duration = const Duration(seconds: 4),
  CSide side = .top, CToastStyle? style,
}) → CToastEntry
CToastAction(String label, {required VoidCallback onPressed})
```

Options: `CSheetVariant` (.attached .floating), `CSheetBarrier` (.dim .blur .none)

<details><summary>Styles</summary>

```dart
CDialogStyle({
  CPartStyle? panel, TextStyle? title, TextStyle? description, CColor? barrier,
  double? maxWidth, CButtonStyle? action,
})
CSheetStyle({
  CPartStyle? panel, CPartStyle? grabber, TextStyle? title, TextStyle? description,
  CColor? barrier, double? maxWidth,
})
CDrawerStyle({CPartStyle? panel, CColor? barrier, double? width})
CToastStyle({
  CPartStyle? panel, TextStyle? title, TextStyle? description, double? maxWidth,
  CButtonStyle? action,
})
```
</details>

### Menus, popovers and tooltips

```dart
CMenuItem(String label, {
  required VoidCallback? onPressed, String? description, CColor? color,
  Widget? leading, Widget? trailing, bool? selected, bool closeOnPress = true,
})
CMenuSection(String title, List<CMenuEntry> items)
CSubmenu(String label, List<CMenuEntry> items, {Widget? leading})
CMenuSeparator()
CMenuCustom(Widget child)
CPopupController.of(BuildContext context) → CPopupController
CMenu({
  required List<CMenuEntry> items, required CPopupBuilder builder,
  CSide side = .bottom, CAlign align = .start, CMenuStyle? style,
})
CContextMenu({
  required List<CMenuEntry> items, required Widget child, CMenuStyle? style,
})
CPopover({
  required WidgetBuilder content, required CPopupBuilder builder, CSide side = .bottom,
  CAlign align = .center, CPopoverStyle? style,
})
CTooltip(String message, {
  required Widget child, CSide side = .top,
  Duration delay = const Duration(milliseconds: 500), CTooltipStyle? style,
})
```

<details><summary>Styles</summary>

```dart
CMenuStyle({
  CPartStyle? panel, CPartStyle? item, TextStyle? section, double? minWidth,
  double? maxWidth, double? maxHeight,
})
CPopoverStyle({CPartStyle? panel, double? maxWidth})
CTooltipStyle({CPartStyle? panel, double? maxWidth})
```
</details>


## Navigation

### Moving around

```dart
CTab<T>(String label, {
  required T value, Widget? leading, int? badge, bool enabled = true,
})
CTabs<T>({
  required T value, required ValueChanged<T> onChanged, required List<CTab<T>> tabs,
  CTabsVariant variant = .segmented, bool expand = false, CTabsStyle? style,
})
CTabView<T>({
  required T value, required ValueChanged<T> onChanged,
  required Map<T, Widget> children,
})
CSidebar<T>({
  required T value, required ValueChanged<T> onChanged,
  required List<CSidebarGroup<T>> groups, Widget? header, Widget? footer,
  bool collapsible = true, CSidebarStyle? style,
})
CSidebarGroup<T>(List<CDestination<T>> destinations, {
  String? title, bool expandable = false,
})
CBreadcrumb(List<CCrumb> items, {int? maxVisible, CBreadcrumbStyle? style})
CCrumb(String label, {VoidCallback? onPressed})
CPagination({
  required int page, required int pageCount, required ValueChanged<int> onChanged,
  int siblings = 1, CPaginationStyle? style,
})
CStepper({
  required int step, required List<CStep> steps, ValueChanged<int>? onChanged,
  Axis axis = .horizontal, CStepperStyle? style,
})
CStep(String title, {String? description, Widget? child, bool error = false})
```

Options: `CTabsVariant` (.segmented .underline)

<details><summary>Styles</summary>

```dart
CTabsStyle({CPartStyle? track, CPartStyle? tab, CPartStyle? indicator})
CSidebarStyle({
  CPartStyle? panel, CPartStyle? item, TextStyle? group, double? width,
  double? collapsedWidth,
})
CBreadcrumbStyle({CPartStyle? item, double? gap})
CPaginationStyle({CPartStyle? item, double? gap})
CStepperStyle({
  CPartStyle? marker, CPartStyle? line, TextStyle? title, TextStyle? description,
})
```
</details>


## Content

### Showing things

```dart
CCard({
  required Widget child, String? title, String? description, Widget? trailing,
  List<Widget> actions = const [], CCardVariant variant = .elevated,
  VoidCallback? onPressed, CCardStyle? style,
})
CList({
  required List<Widget> children, String? header, String? footer, CListStyle? style,
})
CListItem(String title, {
  String? description, Widget? leading, Widget? trailing, VoidCallback? onPressed,
  CColor? color, bool? chevron, bool selected = false, bool enabled = true,
})
CListItem.custom({
  required Widget child, Widget? leading, Widget? trailing, VoidCallback? onPressed,
})
CSwipeActions({
  required Widget child, List<CSwipeAction> start = const [],
  List<CSwipeAction> end = const [], CSwipeActionsStyle? style,
})
CSwipeAction(String label, {
  required Widget icon, required VoidCallback onPressed, CColor color = .accent,
  bool dismisses = false,
})
CTable<T>({
  required List<T> rows, required List<CColumn<T>> columns,
  ValueChanged<T>? onRowPressed, Set<T>? selected, ValueChanged<Set<T>>? onSelected,
  Widget? empty, CTableStyle? style,
})
CColumn<T>(String title, {
  required Widget Function(T row) cell, Comparable<Object> Function(T row)? sortBy,
  double? width, CAlign align = .start,
})
CTree<T>({
  required List<CTreeNode<T>> nodes, T? value, ValueChanged<T>? onChanged,
  Future<List<CTreeNode<T>>> Function(T value)? onExpand, CTreeStyle? style,
})
CTreeNode<T>(String label, {
  required T value, Widget? leading, List<CTreeNode<T>> children = const [],
})
CAccordion({
  required List<CAccordionItem> items, bool multiple = false,
  Set<int> initiallyOpen = const {}, ValueChanged<Set<int>>? onChanged,
  CAccordionVariant variant = .plain, CAccordionStyle? style,
})
CAccordionItem(String title, {
  required Widget child, Widget? leading, bool enabled = true,
})
CCarousel({
  required List<Widget> children, double viewportFraction = 1, bool loop = false,
  Duration? autoplay, ValueChanged<int>? onChanged, bool indicator = true,
  CCarouselStyle? style,
})
CAvatar(String name, {
  ImageProvider? image, CSize size = .md, CColor? color, CAvatarStyle? style,
})
CBadge({
  required Widget child, int? count, String? label, bool visible = true,
  CColor color = .danger, CBadgeStyle? style,
})
CChip(String label, {
  CChipVariant variant = .soft, CColor? color, CSize size = .md, Widget? leading,
  VoidCallback? onPressed, VoidCallback? onRemoved, bool? selected, CChipStyle? style,
})
CSeparator({Axis axis = .horizontal, String? label, CSeparatorStyle? style})
```

Options: `CCardVariant` (.elevated .filled .outlined), `CAccordionVariant` (.plain .surface), `CChipVariant` (.filled .soft .outline .ghost)

<details><summary>Styles</summary>

```dart
CCardStyle({
  CColor? background, CColor? foreground, CBorder? border, CShadow? shadow,
  CRadius? radius, EdgeInsetsGeometry? padding, TextStyle? title,
  TextStyle? description, CStateStyle? hovered, CStateStyle? pressed,
  Map<CCardVariant, CCardStyle>? variants,
})
CListStyle({
  CPartStyle? group, CPartStyle? item, CColor? separator, TextStyle? title,
  TextStyle? description, TextStyle? header,
})
CSwipeActionsStyle({double? actionWidth, TextStyle? label})
CTableStyle({CPartStyle? header, CPartStyle? row, CPartStyle? cell, CColor? separator})
CTreeStyle({CPartStyle? item, double? indent})
CAccordionStyle({
  CPartStyle? group, CPartStyle? header, EdgeInsetsGeometry? content,
  CColor? separator,
})
CCarouselStyle({CPartStyle? indicator, double? gap})
CAvatarStyle({
  CColor? background, CColor? foreground, CBorder? border, CRadius? radius,
  double? size, TextStyle? text,
})
CBadgeStyle({CColor? background, CColor? foreground, CBorder? border, TextStyle? text})
CChipStyle({
  CColor? color, CColor? background, CColor? foreground, CBorder? border,
  CRadius? radius, EdgeInsetsGeometry? padding, TextStyle? text, CStateStyle? hovered,
  CStateStyle? pressed, CStateStyle? selected, Map<CSize, CChipStyle>? sizes,
  Map<CChipVariant, CChipStyle>? variants,
})
CSeparatorStyle({CColor? color, double? thickness, double? indent})
```
</details>

### Status

```dart
CAlert(String title, {
  String? description, CColor? color, Widget? leading, Widget? trailing,
  CAlertStyle? style,
})
CProgress({
  required double? value, String? label, CColor? color, CSize size = .md,
  CProgressStyle? style,
})
CProgress.circle({
  required double? value, Widget? child, CColor? color, CSize size = .md,
  CProgressStyle? style,
})
CSpinner({CSize size = .md, CColor? color})
CSkeleton({
  double? width, double? height, CRadius? radius, bool loading = true, Widget? child,
})
CRefresh({
  required Future<void> Function() onRefresh, required Widget child,
  CRefreshStyle? style,
})
CEmpty(String title, {String? description, Widget? icon, Widget? action})
```

<details><summary>Styles</summary>

```dart
CAlertStyle({
  CColor? color, CColor? background, CColor? foreground, CBorder? border,
  CRadius? radius, EdgeInsetsGeometry? padding, TextStyle? title,
  TextStyle? description,
})
CProgressStyle({CPartStyle? track, CPartStyle? fill})
CRefreshStyle({CColor? color, CColor? track})
```
</details>


## Building blocks

### For your own components

```dart
CPressable({
  required VoidCallback? onPressed,
  required Widget Function(BuildContext context, CPressState state) builder,
  bool? selected, String? semanticLabel,
})
CPressState({
  required Set<WidgetState> states, required double hover, required double press,
  required double focus,
})
CSurface({
  required Widget child, CPartStyle style = const CPartStyle(), CPressState? state,
})
CPopup({
  required WidgetBuilder content, required CPopupBuilder builder, CSide side = .bottom,
  CAlign align = .center,
})
CFieldFrame({required Widget child, String? label, String? description, String? error})
CSpring({
  required double value,
  required Widget Function(BuildContext context, double value) builder,
})
```
