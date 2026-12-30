import 'package:camber/camber.dart';
import 'package:camber_gallery/gallery_page.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const new({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool _dark = true;
  bool _rtl = false;
  bool _largeText = false;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Camber',
      color: const Color(0xFFFFCF1A),
      debugShowCheckedModeBanner: false,
      builder: (context, _) => CamberTheme(
        data: _dark
            ? const CamberThemeData.dark()
            : const CamberThemeData.light(),
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: _largeText ? 2 : 0,
          child: Directionality(
            textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
            child: GalleryPage(
              options: [
                GalleryOption(
                  label: 'Dark',
                  value: _dark,
                  onTap: () => setState(() => _dark = !_dark),
                ),
                GalleryOption(
                  label: 'Right to left',
                  value: _rtl,
                  onTap: () => setState(() => _rtl = !_rtl),
                ),
                GalleryOption(
                  label: 'Large text',
                  value: _largeText,
                  onTap: () => setState(() => _largeText = !_largeText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
