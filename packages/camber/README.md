# Camber

> [!WARNING]
> **Work in progress.** Camber is in early development, so expect breaking changes.

A premium Flutter UI kit with polished, native-feeling components and fluid animations. Built from scratch, without Material or Cupertino.

[Docs](https://aymendn.github.io/camber/docs/) · [Playground](https://aymendn.github.io/camber/playground/)

![Components built with Camber](https://raw.githubusercontent.com/aymendn/camber/main/brand/showcase-light.png)

## Getting started

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const CApp(home: HomePage()));

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Hello',
    children: [
      CButton(
        'Say hi',
        onPressed: () => CToast.show(context, 'Hi!', color: .success),
      ),
    ],
  );
}
```

That page has a large title that folds while scrolling, safe areas, padding, dark mode, and works with a keyboard and a screen reader.

The [docs](https://aymendn.github.io/camber/docs/) cover every component, with live examples.

## Design system in a few lines

Say what is different about yours. Every component works out its look from it:

```dart
CApp(
  theme: const CThemeData(
    accent: .orange,
    radius: 8,
    headingFont: 'Fraunces',
    motion: .lively,
    styles: [
      CButtonStyle(radius: .full),
      CCardStyle(shadow: .none, border: .new(.border)),
    ],
  ),
  home: const HomePage(),
)
```

Change one button in a word, or down to each state:

```dart
CButton('Delete', color: .red, onPressed: delete)

CButton(
  'Upgrade',
  onPressed: upgrade,
  style: const .new(
    color: .violet,
    radius: .full,
    hovered: .new(scale: 1.02),
    pressed: .new(background: .black, scale: .95),
  ),
)
```

Or a part of the screen, including the dialogs opened from there:

```dart
CTheme(data: const .new(accent: .pink, radius: 0), child: checkout)
```

Your own colors, for one mode or both, are `.new(0xFF7C3AED)` and `.adaptive(light: …, dark: …)`. `.from(Colors.red)` takes any Flutter color.

## Pages

```dart
CScaffold(
  title: 'New event',
  footer: CButton('Create', onPressed: save),
  children: [name, place, const Spacer(), hint],
)
```

- Short pages fill the screen, so `Spacer` works. Long ones scroll. `CScaffold.list` and `CScaffold.slivers` do the same for long lists and sticky headers.
- Content passes under both bars, and the footer rides on the keyboard.
- On wide screens, the navigation bar becomes a rail at the side.
- `CPageRoute` slides in on iOS, where dragging from the edge goes back. On Android it rises, and follows the back gesture. Elsewhere it fades.

## Forms

```dart
CForm(
  onSubmit: () => api.signUp(email),
  child: Column(
    spacing: 16,
    children: [
      CTextField(
        label: 'Email',
        validator: CValidators.all([
          CValidators.required(),
          CValidators.email(),
        ]),
        onChanged: (value) => email = value,
      ),
      const CButton.submit('Create account'),
    ],
  ),
)
```

Fields say what is wrong after the first try, and the button shows progress until `onSubmit` is done. Selects, dates, checkboxes, numbers and codes take a `validator` too.

```dart
CSelect(
  label: 'Country',
  value: country,
  searchable: true,
  options: const [
    COption('Japan', value: 'jp'),
    COption('Morocco', value: 'ma'),
  ],
  onChanged: (value) => setState(() => country = value),
)
```

A select opens in a sheet on phones and in a menu on larger screens. `CSelect.multiple` picks several, and `onSearch` asks your server.

## Messages, dialogs and sheets

```dart
CToast.show(context, 'Deleted', action: .new('Undo', onPressed: restore));

final delete = await CDialog.confirm(context, title: 'Delete this project?');

final accepted = await CSheet.show<bool>(
  context,
  detents: const [.fraction(.5), .fraction(1)],
  builder: (context) => CSheet(
    title: 'Terms of service',
    actions: [
      CButton('Accept', onPressed: () => Navigator.pop(context, true)),
    ],
    child: const Terms(),
  ),
);
```

`detents` are the heights a sheet rests at. Lists inside move together with it.

## Commands and previews

Use an enum or another application type for command values. Dismissing the palette returns null.

```dart
final action = await CCommandPalette.show<String>(
  context,
  commands: const [
    CCommand('new', 'New document', keywords: ['file']),
    CCommand('save', 'Save changes'),
  ],
);
```

`CHoverCard(child: avatar, content: (context) => profile)` opens on hover, focus or long press. Use `CAvatarGroup(children: avatars, maxVisible: 3)` to show three portraits and the remaining count.

## Editing and arranging content

```dart
CChipInput(value: tags, onChanged: (next) => setState(() => tags = next))
CColorPicker(value: color, onChanged: (next) => setState(() => color = next))
```

Enter or a comma adds a tag. Backspace removes the last tag when the draft is empty. Set `showAlpha: true` to edit opacity.

```dart
CSortableList<String>(
  items: chapters,
  itemKey: ValueKey.new,
  itemBuilder: (_, title) => CCard(title: title),
  onChanged: (next) => setState(() => chapters = next),
)
```

Give each row a stable, unique key. Use `shrinkWrap: true` for a short list inside a scrolling page.

`CResizablePanels(first: files, second: editor, initialFraction: .3)` gives the first pane 30% of the available space. Give the split a bounded width and height. Pass `fraction` and `onChanged` to store the split yourself.

Use `CTimeline(items: events)` with a `CTimelineItem` for each event. Add a timestamp with `trailing` and custom content with `child`.

## Motion

```dart
const CThemeData(
  motion: .new(speed: 1.2, page: .fade, dialog: .new(opacity: 0, scale: .8)),
)
```

One value changes how the whole app moves. `CReveal` and `CSpringBuilder` do the same for your own widgets, and all of it respects reduced motion.

## Your own components

Draw them with a `CSurface`, and they follow the theme and take styles like the built-in ones. The [docs](https://aymendn.github.io/camber/docs/your-own-component/) have a complete example.

## Font

Text is set in [Inter](https://rsms.me/inter), which comes with the package. iOS and macOS apps use San Francisco instead. Set `font` in the theme to use your own.
