import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:camber_lints/src/color_twice.dart';
import 'package:camber_lints/src/fixed_side.dart';
import 'package:camber_lints/src/material_import.dart';
import 'package:camber_lints/src/raw_color.dart';

/// Where the analysis server finds the rules.
final plugin = CamberLints();

/// The rules of Camber. They are on by default.
class CamberLints extends Plugin {
  @override
  String get name => 'Camber';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerWarningRule(RawColor())
      ..registerFixForRule(RawColor.code, WrapColor.new)
      ..registerWarningRule(FixedSide())
      ..registerFixForRule(FixedSide.code, FollowReadingDirection.new)
      ..registerWarningRule(MaterialImport())
      ..registerFixForRule(MaterialImport.code, ImportWidgets.new)
      ..registerWarningRule(ColorTwice())
      ..registerFixForRule(ColorTwice.code, RemoveColor.new);
  }
}
