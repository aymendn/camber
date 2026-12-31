import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/display.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:camber_gallery/playgrounds/navigation.dart';
import 'package:camber_gallery/scenes.dart';
import 'package:flutter/widgets.dart';

const iconBadgePage = GalleryPage(
  id: 'icon-badge',
  title: 'Icon badge',
  summary: 'A tinted container for an icon, in rows, dialogs and cards.',
  playground: iconBadgePlayground,
  builder: _iconBadge,
);

const stepFlowPage = GalleryPage(
  id: 'step-flow',
  title: 'Step flow',
  summary: 'Slides between steps in the reading direction and resizes to fit.',
  keywords: 'wizard onboarding',
  playground: stepFlowPlayground,
  builder: _stepFlow,
);

const chipGroupPage = GalleryPage(
  id: 'chip-group',
  title: 'Chip group',
  summary: 'Chooses one or several chips, wrapped or scrolling.',
  playground: chipGroupPlayground,
  builder: _chipGroup,
);

const imagePage = GalleryPage(
  id: 'image',
  title: 'Image',
  summary: 'Rounded images with skeleton loading, fallback and a viewer.',
  keywords: 'viewer photo zoom gallery',
  playground: imagePlayground,
  builder: _image,
);

Widget _iconBadge(BuildContext context) => demos([
  Demo(
    title: 'Colors',
    code: '''
CIconBadge(const Icon(checkIcon), color: .success)
CIconBadge(const Icon(trashIcon), color: .danger, size: .lg)''',
    child: DemoRow(
      children: [
        for (final (color, icon) in const [
          (CColor.neutral, DemoIcon.search),
          (CColor.accent, DemoIcon.bell),
          (CColor.success, DemoIcon.check),
          (CColor.warning, DemoIcon.star),
          (CColor.danger, DemoIcon.trash),
        ])
          CIconBadge(icon.widget, color: color),
      ],
    ),
  ),
  Demo(
    title: 'Variants and sizes',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        DemoRow(
          children: [
            for (final variant in CVariant.values)
              CIconBadge(
                DemoIcon.heart.widget,
                variant: variant,
                color: .accent,
              ),
          ],
        ),
        DemoRow(
          children: [
            for (final size in CSize.values)
              CIconBadge(DemoIcon.mail.widget, size: size, color: .accent),
          ],
        ),
      ],
    ),
  ),
]);

Widget _stepFlow(BuildContext context) => demos([
  Demo(
    title: 'Onboarding',
    note: 'Pairs with CStepper.dots and adjusts its height for each step.',
    code: '''
Column(
  spacing: 20,
  children: [
    CStepper.dots(step: step, count: 3),
    CStepFlow(
      step: step,
      children: const [AccountStep(), ProfileStep(), ReviewStep()],
    ),
  ],
)''',
    child: Stateful<int>(
      initial: 0,
      builder: (step, setStep) => CCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            CStepper.dots(step: step, count: 3, onChanged: setStep),
            CStepFlow(
              step: step,
              children: const [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    CTextField(
                      variant: .inset,
                      label: 'Workspace',
                      placeholder: 'Acme Studio',
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    CTextField(
                      variant: .inset,
                      label: 'Your name',
                      placeholder: 'Lina Haddad',
                    ),
                    CTextField(
                      variant: .inset,
                      label: 'Role',
                      placeholder: 'Product designer',
                    ),
                  ],
                ),
                CCard(
                  variant: .filled,
                  title: 'Ready to launch',
                  description:
                      'You can invite teammates from settings anytime.',
                ),
              ],
            ),
            DemoRow(
              children: [
                CButton(
                  'Back',
                  variant: .soft,
                  onPressed: step == 0 ? null : () => setStep(step - 1),
                ),
                CButton(
                  step < 2 ? 'Next' : 'Start over',
                  onPressed: () => setStep(step < 2 ? step + 1 : 0),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
  Demo(
    title: 'Vertical, and keeps what you typed',
    code: '''
CStepFlow(
  step: step,
  axis: Axis.vertical,
  keepAlive: true,
  style: const .new(offset: .2, spring: .bouncy),
  children: const [AccountStep(), ProfileStep()],
)''',
    child: Stateful<int>(
      initial: 0,
      builder: (step, setStep) => CCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            CStepFlow(
              step: step,
              axis: Axis.vertical,
              keepAlive: true,
              style: const .new(offset: .2, spring: .bouncy),
              children: const [
                CTextField(
                  variant: .inset,
                  label: 'Project',
                  placeholder: 'Type something, then go on',
                ),
                CTextField(
                  variant: .inset,
                  label: 'Notes',
                  placeholder: 'It is still there when you go back',
                  maxLines: 4,
                  minLines: 4,
                ),
              ],
            ),
            CButton(
              step == 0 ? 'Continue' : 'Back',
              onPressed: () => setStep(1 - step),
            ),
          ],
        ),
      ),
    ),
  ),
]);

const List<COption<String>> _categories = [
  COption('All', value: 'all'),
  COption('Design', value: 'design'),
  COption('Engineering', value: 'eng'),
  COption('Marketing', value: 'mkt'),
  COption('Operations', value: 'ops'),
  COption('Support', value: 'support'),
];

Widget _chipGroup(BuildContext context) => demos([
  Demo(
    title: 'Single choice',
    code: '''
CChipGroup(
  label: 'Category',
  value: category,
  onChanged: (value) => setState(() => category = value),
  options: const [
    COption('All', value: 'all'),
    COption('Design', value: 'design'),
    COption('Code', value: 'code'),
  ],
)''',
    child: Stateful<String?>(
      initial: 'all',
      builder: (value, setValue) => CChipGroup<String>(
        label: 'Category',
        value: value,
        options: _categories,
        onChanged: setValue,
        onCleared: () => setValue(null),
      ),
    ),
  ),
  Demo(
    title: 'Multiple with max',
    note: 'Pick up to three topics.',
    code: '''
CChipGroup.multiple(
  label: 'Topics',
  value: topics,
  max: 3,
  onChanged: (next) => setState(() => topics = next),
  options: options,
)''',
    child: Stateful<Set<String>>(
      initial: const {'design', 'eng'},
      builder: (value, setValue) => CChipGroup<String>.multiple(
        label: 'Topics',
        description: 'Up to 3 choices.',
        value: value,
        max: 3,
        options: _categories,
        onChanged: setValue,
      ),
    ),
  ),
  Demo(
    title: 'Scrolling filter bar',
    note: 'Stays on one row with faded edges.',
    child: Stateful<String?>(
      initial: 'all',
      builder: (value, setValue) => CChipGroup<String>(
        value: value,
        layout: .scroll,
        options: _categories,
        onChanged: setValue,
      ),
    ),
  ),
  const Demo(
    title: 'Loading',
    child: CChipGroup<String>(
      label: 'Filters',
      value: null,
      onChanged: null,
      options: [],
      loading: true,
    ),
  ),
]);

Widget _image(BuildContext context) {
  final photos = Scene.values.map(SceneImage.new).toList();
  const captions = [
    'Warm gradient study',
    'Coastal horizon',
    'Pine canopy light',
  ];
  return demos([
    Demo(
      title: 'Gallery and viewer',
      note: 'Tap any image to open the full-screen viewer with zoom.',
      code: '''
CImage(
  image,
  aspectRatio: 4 / 3,
  radius: .lg,
  heroTag: 'photo-0',
  onPressed: () => CImageViewer.show(
    context,
    images: photos,
    initialIndex: 0,
    heroTags: const ['photo-0', 'photo-1', 'photo-2'],
  ),
)''',
      child: Row(
        spacing: 12,
        children: [
          for (var i = 0; i < photos.length; i++)
            Expanded(
              child: CImage(
                photos[i],
                aspectRatio: 4 / 3,
                radius: .lg,
                heroTag: 'gallery-photo-$i',
                semanticLabel: captions[i],
                onPressed: () => CImageViewer.show(
                  context,
                  images: photos,
                  initialIndex: i,
                  heroTags: [
                    for (var j = 0; j < photos.length; j++) 'gallery-photo-$j',
                  ],
                  captions: captions,
                ),
              ),
            ),
        ],
      ),
    ),
    const Demo(
      title: 'Fallback',
      note: 'Shown when the image is missing or fails to load.',
      child: DemoRow(
        children: [
          CImage(null, width: 120, height: 90),
          CImage(null, width: 90, height: 90, radius: .full),
        ],
      ),
    ),
  ]);
}
