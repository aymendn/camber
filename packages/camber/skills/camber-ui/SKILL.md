---
name: camber-ui
description: Build Flutter screens with the Camber UI kit (package:camber, widgets that start with C such as CButton, CScaffold and CThemeData). Use when writing, changing or reviewing UI code in an app that depends on camber, making a design system or theme with it, or replacing Material or Cupertino widgets with it.
---

# Camber

Camber is a complete Flutter UI kit. Every component looks finished without any styling, follows one theme, and handles dark mode, safe areas, keyboards, screen readers and right-to-left text. Do not rebuild any of that by hand.

## Rules

1. Import `package:camber/camber.dart` and `package:flutter/widgets.dart`. Never import Material or Cupertino. Camber has its own version of nearly all of it.
2. The required text comes first and is a plain `String`: `CButton('Save')`, never `child: Text('Save')`. To show another widget, use the `.custom` constructor.
3. Style only what the design asks for. Start without `style`, `padding` and `SizedBox`. A `CScaffold` already adds padding and spacing between its children.
4. Colors are `CColor`s, written short: `.accent`, `.danger`, `.red`, `.new(0xFF0F766E)`. A Flutter `Color` goes in with `.from(color)`.
5. `color` is the meaning, `variant` the weight (`.filled`, `.soft`, `.outline`, `.ghost`) and `style` the details. Do not set both `color` and a `background` in `style`.
6. What should change everywhere belongs in `CThemeData`, not on each widget.
7. The state is yours: pass `value` and `onChanged`, then `setState`. `null` means nothing is selected. A `null` callback disables the component.
8. Choices are `COption('Label', value: value)`, tabs `CTab('Label', value: value)`, sections `CDestination('Label', value: value, icon: icon)`.
9. Overlays open with a static `show` that takes the context first: `CDialog.show`, `CSheet.show`, `CDrawer.show`, `CToast.show(context, 'Saved')`. Ask yes or no with `await CDialog.confirm(...)`.
10. `onPressed` may return a `Future`. The button then shows progress and ignores more taps, so do not keep a loading flag. Pass `loading: false` when the button opens a dialog or sheet.
11. Use `start` and `end`, never `left` and `right`.
12. Names are the same everywhere: `leading`, `trailing`, `label`, `description`, `error`, `placeholder`, `enabled`, `size`, `actions`. There is no `prefix`, `hint`, `subtitle` or `onTap`.

Dart cannot work out the type of a short name inside of a list or of a closure's parameter. Write it on the component: `CTable<Order>(…)`, `CTabs<CThemeMode>(…)`.

## Start an app

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(
  const CApp(
    theme: CThemeData(accent: .violet, radius: 16),
    home: HomePage(),
  ),
);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Hello',
    children: [
      CButton('Say hi', onPressed: () => CToast.show(context, 'Hi!')),
    ],
  );
}
```

## A form

```dart
class SignInPage extends StatefulWidget {
  const SignInPage({required this.signIn, super.key});

  final Future<void> Function(String email, String password) signIn;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  String _email = '';
  String _password = '';

  @override
  Widget build(BuildContext context) => CForm(
    onSubmit: () => widget.signIn(_email, _password),
    child: CScaffold(
      title: 'Welcome back',
      footer: const CButton.submit('Sign in'),
      children: [
        CTextField(
          label: 'Email',
          keyboardType: TextInputType.emailAddress,
          validator: CValidators.email(),
          onChanged: (value) => _email = value,
        ),
        CTextField.password(
          validator: CValidators.minLength(8),
          onChanged: (value) => _password = value,
        ),
      ],
    ),
  );
}
```

## A settings page

```dart
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _alerts = true;
  String _language = 'en';

  Future<void> _delete() async {
    final sure = await CDialog.confirm(
      context,
      title: 'Delete your account?',
      description: 'You can not get it back.',
      confirm: 'Delete',
      color: .danger,
    );
    if (sure && mounted) CToast.show(context, 'Account deleted');
  }

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Settings',
    children: [
      CSwitch(
        label: 'Notifications',
        value: _alerts,
        onChanged: (value) => setState(() => _alerts = value),
      ),
      CSelect(
        label: 'Language',
        value: _language,
        onChanged: (value) => setState(() => _language = value),
        options: const [
          COption('English', value: 'en'),
          COption('العربية', value: 'ar'),
        ],
      ),
      CButton(
        'Delete account',
        variant: .soft,
        color: .danger,
        onPressed: _delete,
      ),
    ],
  );
}
```

## A design system

```dart
const brand = CThemeData(
  accent: .new(0xFF0F766E),
  radius: 8,
  density: .comfortable,
  motion: .calm,
  dark: .new(accent: .teal),
  styles: [
    CButtonStyle(radius: .full, sizes: {.lg: .new(height: 60)}),
    CCardStyle(shadow: .none, border: .new(.border)),
  ],
);
```

Every component works out its look from these values. Read [theming](references/theming.md) before adding many `styles`.

## Finish

Run `flutter analyze` and fix everything it finds. If the project uses `camber_lints`, it also explains and fixes the usual mistakes.

## Components

Read the page of a component before you use it for the first time. Each has samples and every parameter.

<!-- pages -->

**Start**

- [Introduction](references/introduction.md): Camber is a set of Flutter widgets for building forms, navigation and feedback on mobile, desktop and web.
- [Installation](references/installation.md): Add Camber to a Flutter project.
- [Your first screen](references/first-screen.md): Run a settings screen with dark mode, in about thirty lines.
- [Ready-made screens](references/screens.md): Copy a whole screen into your app and make it yours.

**Theming**

- [Theming](references/theming.md): Change one value for the whole app, or one detail of one button.
- [Typography and fonts](references/typography.md): Use the theme’s type scale to keep text sizes and line heights consistent across screens.
- [Motion](references/motion.md): Change how the whole app moves, or give one thing its own animation.
- [Your own component](references/your-own-component.md): Make components that follow the theme like the ones that come with Camber.

**Actions**

- [Button](references/button.md): Use a button to run an action, such as saving a draft or opening a dialog.
- [Command palette](references/command-palette.md): Find an action by name or keyword and run it from the keyboard.

**Forms**

- [Form](references/form.md): Check a group of fields together and submit them once they are valid.
- [Text field](references/text-field.md): Collect a line of text or let a longer answer grow into a text area.
- [Code field](references/code-field.md): Collect a short verification code in a single input displayed as separate characters.
- [Select](references/select.md): Choose one value or several from a list without keeping every option on screen.
- [Switch](references/switch.md): Turn a setting on or off and apply the change immediately.
- [Checkbox](references/checkbox.md): Let people select any number of independent options before submitting a form.
- [Radio](references/radio.md): Show a short list of mutually exclusive choices side by side or in a column.
- [Slider](references/slider.md): Adjust a numeric setting over a range, such as volume or brightness.
- [Number field](references/number-field.md): Enter a number directly or adjust it with step buttons.
- [Autocomplete](references/autocomplete.md): Suggest options while people type, and still accept any text.
- [Toggle group](references/toggle-group.md): A row of buttons that stay on, in any combination.
- [Color picker](references/color-picker.md): Choose a color by hue, saturation and brightness, with optional opacity.
- [Chip input](references/chip-input.md): Turn typed or pasted text into removable tags.
- [Chip group](references/chip-group.md): Choose one or several options with chips, wrapped or on a scrolling row.
- [Input formatting](references/input-formatting.md): Format phone numbers, cards and money in a text field while people type.

**Dates**

- [Calendar](references/calendar.md): Pick a single day or an inclusive date range on a month grid.
- [Date field](references/date-field.md): Choose dates from a field that opens a calendar in a sheet or popover.
- [Time field](references/time-field.md): Pick a time of the day, with 12 or 24 hours like the device.

**App structure**

- [App](references/app.md): The start of an app, with a theme and pages.
- [Scaffold](references/scaffold.md): Build a whole page: bars, scrolling, safe areas, keyboard, padding and spacing.
- [App bar](references/app-bar.md): Give a page a title, a way back and a place for common actions.
- [Navigation bar](references/navigation-bar.md): Switch between two to five top-level sections of an app.
- [Sidebar](references/sidebar.md): The navigation of an app on large screens.
- [Resizable panels](references/resizable-panels.md): Let people divide space between panels by dragging the dividers between them.

**Gestures**

- [Pull to refresh](references/pull-to-refresh.md): Reload a vertical scroll view by pulling down at the top.
- [Swipe actions](references/swipe-actions.md): Reveal row actions with a horizontal swipe.
- [Sortable list](references/sortable-list.md): Drag rows into a new order and get the updated list.

**Navigation**

- [Tabs](references/tabs.md): Switch between related views while keeping the surrounding screen in place.
- [Tab view](references/tab-view.md): Swipe between the views of your tabs.
- [Breadcrumb](references/breadcrumb.md): Show where a page is, and the way back up.
- [Pagination](references/pagination.md): Go through the pages of a long list.
- [Stepper](references/stepper.md): Show how far someone is in a task with a few steps.
- [Page transitions](references/page-transitions.md): Push a screen with a transition and back gesture suited to the current platform.
- [Step flow](references/step-flow.md): Slide forward and back between steps while smoothly resizing to fit each view.

**Overlays**

- [Dialog](references/dialog.md): Ask for a decision before the user continues.
- [Bottom sheet](references/bottom-sheet.md): Show a task over the current screen with a panel people can drag between resting heights.
- [Menu](references/menu.md): Offer a short list of actions next to the control that opens it.
- [Popover](references/popover.md): Attach extra information or a small form to a trigger.
- [Tooltip](references/tooltip.md): Explain an unfamiliar control on hover, keyboard focus or long press.
- [Drawer](references/drawer.md): Open a panel from the side of the screen.
- [Hover card](references/hover-card.md): Preview a person, link or other item on hover, focus or long press.

**Display**

- [Accordion](references/accordion.md): Let people expand the sections they need in a long list of details.
- [Avatar](references/avatar.md): Identify a person with a photo or initials.
- [Card](references/card.md): Group related content on a shared surface.
- [Chip](references/chip.md): Mark a status, filter a list, or show something people picked.
- [Separator](references/separator.md): Draw a line between neighboring sections of content.
- [Badge](references/badge.md): Attach a count or status dot to an existing widget.
- [List](references/list.md): Group related rows under one heading with optional leading and trailing controls.
- [Table](references/table.md): Show rows of data that can be sorted, selected and opened.
- [Tree](references/tree.md): Show rows inside of rows, such as files in folders.
- [Carousel](references/carousel.md): Swipe through slides, one at a time.
- [Timeline](references/timeline.md): Show events in sequence with markers, timestamps and details.
- [Avatar group](references/avatar-group.md): Show overlapping portraits and a count of the people left out.
- [Charts](references/charts.md): Plot typed records, compare series and inspect individual readings.
- [Icon badge](references/icon-badge.md): Frame an icon in a tinted squircle for list rows, dialogs, sheets and cards.
- [Image](references/image.md): Show rounded images with skeleton loading, fallback handling and a full-screen viewer.

**AI**

- [AI chat](references/ai.md): Compose chat transcripts, prompt inputs, streaming Markdown, agent workflows and cited outputs with camber_ai.
- [Conversation](references/conversation.md): Display a scrollable chat transcript that follows streaming messages and shows a jump button when scrolled away.
- [Message](references/message.md): Display user bubbles and full-width assistant replies with optional avatars, headers, attachments and actions.
- [Message actions](references/message-actions.md): Group compact action controls below a message and wrap them cleanly when horizontal space runs out.
- [Suggestion](references/suggestion.md): Offer tappable starter prompts or follow-up questions in a pill-shaped button.
- [Streaming indicator](references/streaming-indicator.md): Show animated dots with a live-region announcement while an assistant prepares or streams a reply.
- [Prompt input](references/prompt-input.md): Compose multiline prompts with keyboard submission, stop controls, attachments and toolbar slots.
- [Attachment](references/attachment.md): Display a file or image attachment with upload progress, error retry and remove actions.
- [Attachments](references/attachments.md): Arrange multiple attachments in wrapping tiles or a full-width vertical list.
- [Model selector](references/model-selector.md): Let users pick an AI model from a compact pill button and popover menu.
- [Voice button](references/voice-button.md): Toggle voice input with a sound-reactive pulse ring around a microphone button.
- [Markdown](references/markdown.md): Render streaming Markdown replies with safe text-only HTML, selectable blocks, tables and keyboard-accessible links.
- [Code block](references/code-block.md): Display monospace code with a language header, horizontal scrolling and a one-tap copy button.
- [Tool call](references/tool-call.md): Show an agent tool's live status in a collapsible disclosure for inputs, results, errors or approvals.
- [Reasoning](references/reasoning.md): Present a collapsible summary of an assistant's intermediate reasoning steps.
- [Approval](references/approval.md): Request explicit user confirmation for a proposed agent action and display the persisted decision.
- [Artifact](references/artifact.md): Display a structured preview alongside an optional source tab in a bordered card.
- [Sources](references/sources.md): Group citations or custom source rows inside a collapsible disclosure that hides when empty.
- [Citation](references/citation.md): Render a compact reference chip for inline citations or inside a sources group.

**Feedback**

- [Toast](references/toast.md): Confirm an action with a short message that leaves the current screen usable.
- [Alert](references/alert.md): Keep a message visible beside the content it concerns.
- [Skeleton](references/skeleton.md): Reserve the shape of content while it loads.
- [Spinner](references/spinner.md): Show that work is in progress when the remaining time is unknown.
- [Progress](references/progress.md): Show how much work is complete as a bar or a ring.
- [Empty](references/empty.md): Say why there is nothing here, and what to do about it.
- [Async view](references/async-view.md): Switch cleanly between loading, error, empty and content.
- [Loading overlay](references/loading-overlay.md): Block interaction with a screen or card while work runs.

**Guides**

- [Accessibility](references/accessibility.md): Check that people can understand and operate your screen with touch, a keyboard and a screen reader.
- [Using go_router](references/go-router.md): Keep your route definitions and give each destination a Camber page transition.
- [Using Material](references/material.md): Use Camber inside an existing Material app while keeping your navigator, screens and Material theme.

<!-- /pages -->
