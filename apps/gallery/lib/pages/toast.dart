import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const toastPage = GalleryPage(
  id: 'toast',
  title: 'Toast',
  summary: 'A short message on top of everything, for a few seconds.',
  builder: _toast,
);

Widget _toast(BuildContext context) => demos([
  Demo(
    title: 'Colors',
    note: 'Open a few. Swipe one away, or rest the mouse on them.',
    code: '''
showCToast(
  context: context,
  toast: const CToast(color: .success, title: Text('Changes saved')),
);''',
    child: DemoRow(
      children: [
        for (final (color, title, description) in [
          (CColor.neutral, 'Link copied', null),
          (CColor.accent, 'New version available', 'Restart to update.'),
          (CColor.success, 'Changes saved', null),
          (CColor.warning, 'Storage almost full', '1 GB left of 15 GB.'),
          (CColor.danger, 'Payment failed', 'Check your card and try again.'),
        ])
          CButton(
            variant: CButtonVariant.tertiary,
            onPressed: () => showCToast(
              context: context,
              toast: CToast(
                color: color,
                title: Text(title),
                description: description == null ? null : Text(description),
              ),
            ),
            child: Text(titleOf(color)),
          ),
      ],
    ),
  ),
  Demo(
    title: 'With an action',
    code: '''
showCToast(
  context: context,
  toast: CToast(
    title: const Text('Message deleted'),
    action: Builder(
      builder: (context) => CButton(
        size: .sm,
        onPressed: () {
          CToastEntry.of(context).close();
          restore();
        },
        child: const Text('Undo'),
      ),
    ),
  ),
);''',
    child: DemoRow(
      children: [
        CButton(
          variant: CButtonVariant.dangerSoft,
          leading: DemoIcon.trash.widget,
          onPressed: () => showCToast(
            context: context,
            toast: CToast(
              title: const Text('Message deleted'),
              action: Builder(
                builder: (context) => CButton(
                  variant: CButtonVariant.tertiary,
                  size: CSize.sm,
                  onPressed: CToastEntry.of(context).close,
                  child: const Text('Undo'),
                ),
              ),
            ),
          ),
          child: const Text('Delete message'),
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Progress',
    note: 'One toast that changes when the work is done.',
    code: '''
final toast = showCToast(
  context: context,
  duration: null,
  toast: const CToast(loading: true, title: Text('Uploading 3 photos')),
);
await upload();
toast.update(const CToast(color: .success, title: Text('Photos uploaded')));''',
    child: DemoRow(children: [_Upload()]),
  ),
  Demo(
    title: 'From the bottom, until closed',
    child: DemoRow(
      children: [
        CButton(
          variant: CButtonVariant.outline,
          onPressed: () => showCToast(
            context: context,
            position: CToastPosition.bottom,
            duration: null,
            toast: const CToast(
              title: Text('You are offline'),
              description: Text('Changes are saved on this device.'),
              closeButton: true,
            ),
          ),
          child: const Text('Go offline'),
        ),
      ],
    ),
  ),
]);

class _Upload extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CButton(
    onPressed: () async {
      final toast = showCToast(
        context: context,
        duration: null,
        toast: const CToast(loading: true, title: Text('Uploading 3 photos')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      toast.update(
        const CToast(color: CColor.success, title: Text('Photos uploaded')),
      );
    },
    child: const Text('Upload'),
  );
}
