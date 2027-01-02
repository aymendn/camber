import 'package:camber/camber.dart';
import 'package:camber_gallery/playground.dart';
import 'package:flutter/widgets.dart';

// Controls that many components share.

PlaygroundChoice<CSize> sizeControl() =>
    playgroundEnum('Size', CSize.values, .md, param: 'size');

PlaygroundChoice<CVariant> variantControl([CVariant initial = .filled]) =>
    playgroundEnum('Variant', CVariant.values, initial, param: 'variant');

PlaygroundChoice<CFieldVariant> fieldVariantControl() =>
    playgroundEnum('Variant', CFieldVariant.values, .surface, param: 'variant');

PlaygroundChoice<CPresentation> presentationControl() => playgroundEnum(
  'Presentation',
  CPresentation.values,
  .adaptive,
  param: 'presentation',
);

PlaygroundChoice<CSide> sideControl(CSide initial) =>
    playgroundEnum('Side', CSide.values, initial, param: 'side');

PlaygroundChoice<CAlign> alignControl(CAlign initial) =>
    playgroundEnum('Align', CAlign.values, initial, param: 'align');

PlaygroundChoice<Axis> axisControl([Axis initial = .horizontal]) =>
    playgroundEnum('Direction', Axis.values, initial, param: 'axis');

const enabledControl = PlaygroundToggle('Enabled', true, param: 'enabled');

/// For components without `enabled`, which are off without a callback.
const interactiveControl = PlaygroundToggle('Enabled', true);

final errorControl = PlaygroundToggle.on('Error', "error: 'Check this again.'");

/// The argument that saves a value: `onChanged: (value) => …`.
String saves(String name, {bool enabled = true}) => enabled
    ? 'onChanged: (value) => setState(() => $name = value)'
    : 'onChanged: null';

const aiImport = "import 'package:camber_ai/camber_ai.dart';";
const camberImport = "import 'package:camber/camber.dart';";
const widgetsImport = "import 'package:flutter/widgets.dart';";

/// A function that returns what [call] makes, as a complete file.
String codeFile(List<String> imports, String signature, String call) =>
    '${imports.join('\n')}\n\n'
    '$signature =>\n    ${call.replaceAll('\n', '\n    ')};';
