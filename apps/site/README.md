# Camber site

Run `flutter pub get` at the workspace root. In this folder, run
`dart pub global activate jaspr_cli 0.23.5` once, then use the following commands.

- `dart pub global run jaspr_cli:jaspr serve` previews the site.
- `dart test` checks rendering, navigation, fragments and API references.
- `dart pub global run jaspr_cli:jaspr build` generates `build/jaspr` for /camber/.

The deployment workflow copies the gallery into `playground/` after building
the site. To test embeds locally, build the gallery with
`flutter build web --wasm --base-href /camber/playground/` in ../gallery, copy
its build/web into the static site as playground and serve the result at /camber/.

## Add a page

Copy a file in [content/docs](content/docs). Its filename becomes the slug.
The introduction lives at docs/. Use a group from [content.dart](lib/docs/content.dart)
and a unique integer order within that group. The description is both the lead
sentence and the search engine description. Restart the server after editing.

Component pages set `example` to the gallery page id and optionally `demo` to a
zero-based child index. Omit both for guides. Use level-two headings for the
outline and search, fenced dart blocks for highlighted snippets, and site-relative
links such as `[Button](docs/button/)`. The document base includes the project path.

Place declarations on their own lines under the API heading, separated by blank
lines. For example, `<Api name="CButton"/>`. Classes, named constructors, enums
and functions come from the Dart AST. Style tables start collapsed.
The Copy page menu on every page serves the same generated Markdown. Unknown names
fail the build. The same source generates docs/search.json, docs/*.md, llms.txt
and sitemap.xml. No client-side Dart or Markdown processing is needed for docs.

## Playground navigation

The docs define the group icons, order and example IDs for both sidebars.
After changing a group, order or example, run `dart run tool/navigation.dart`
here and include the updated gallery navigation file. Shared examples appear
once. The gallery test checks that every public page has one entry.
