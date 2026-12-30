import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(
  CamberTheme(
    data: const CamberThemeData.dark(),
    child: Builder(
      builder: (context) =>
          ColoredBox(color: CamberTheme.of(context).colors.background),
    ),
  ),
);
