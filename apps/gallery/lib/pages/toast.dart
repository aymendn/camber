import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/overlays.dart';
import 'package:flutter/widgets.dart';

const toastPage = GalleryPage(
  id: 'toast',
  title: 'Toast',
  summary: 'A short message on top of everything, for a few seconds.',
  keywords: 'snackbar notification',
  playground: toastPlayground,
  builder: _toast,
);

Widget _toast(BuildContext context) => demos([
  Demo(
    title: 'Colors',
    note: 'Open a few. Swipe one away, or rest the mouse on them.',
    code: '''
CToast.show(context, 'Changes saved', color: .success);''',
    child: DemoRow(
      children: [
        for (final (name, color, title, description) in [
          ('Neutral', null, 'Link copied', null),
          (
            'Accent',
            CColor.accent,
            'New version available',
            'Restart to update.',
          ),
          ('Success', CColor.success, 'Changes saved', null),
          (
            'Warning',
            CColor.warning,
            'Storage almost full',
            '1 GB left of 15 GB.',
          ),
          (
            'Danger',
            CColor.danger,
            'Payment failed',
            'Check your card and try again.',
          ),
        ])
          CButton(
            name,
            onPressed: () => CToast.show(
              context,
              title,
              color: color,
              description: description,
            ),
            variant: .soft,
          ),
      ],
    ),
  ),
  Demo(
    title: 'Soft',
    note: 'Tinted surfaces for stronger status recognition.',
    code: '''
CToast.show(context, 'Changes saved', variant: .soft, color: .success);''',
    child: DemoRow(
      children: [
        for (final (name, color, title) in [
          ('Success', CColor.success, 'Changes saved'),
          ('Warning', CColor.warning, 'Storage almost full'),
          ('Danger', CColor.danger, 'Payment failed'),
        ])
          CButton(
            name,
            onPressed: () =>
                CToast.show(context, title, variant: .soft, color: color),
            variant: .soft,
            color: color,
          ),
      ],
    ),
  ),
  Demo(
    title: 'With an action',
    code: '''
CToast.show(
  context,
  'Message deleted',
  action: CToastAction('Undo', onPressed: restore),
);''',
    child: DemoRow(
      children: [
        CButton(
          'Delete message',
          leading: DemoIcon.trash.widget,
          onPressed: () => CToast.show(
            context,
            'Message deleted',
            action: CToastAction('Undo', onPressed: () {}),
          ),
          variant: .soft,
          color: .danger,
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Progress',
    note: 'One toast that changes when the work is done.',
    code: '''
final toast = CToast.show(context, 'Uploading 3 photos', loading: true);
await upload();
toast.update('Photos uploaded', color: .success);''',
    child: DemoRow(children: [_Upload()]),
  ),
  Demo(
    title: 'From the bottom, until closed',
    child: DemoRow(
      children: [
        CButton(
          'Go offline',
          onPressed: () => CToast.show(
            context,
            'You are offline',
            description: 'Changes are saved on this device.',
            side: .bottom,
            duration: null,
            closeButton: true,
          ),
          variant: .outline,
        ),
      ],
    ),
  ),
]);

class _Upload extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CButton(
    'Upload',
    onPressed: () async {
      final toast = CToast.show(context, 'Uploading 3 photos', loading: true);
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      toast.update('Photos uploaded', color: .success);
    },
  );
}
