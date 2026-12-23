import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import 'preferences.dart';

class CustomizeScreen extends StatelessWidget {
  const CustomizeScreen({
    super.key,
    required this.controller,
    required this.onEditName,
    required this.onReplayIntro,
  });

  final AppController controller;
  final VoidCallback onEditName;
  final VoidCallback onReplayIntro;

  @override
  Widget build(BuildContext context) {
    final prefs = controller.preferences;
    final clay = context.clay;
    final info = timeOfDayGreeting();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 176),
      children: [
        const PageHeading(
          'Make it yours',
          'Your music deserves its own soft clay world.',
        ),
        // Live Clay Appearance Preview
        ClaySurface(
          radius: 30,
          depth: 1.0,
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 220),
            child: IntrinsicHeight(
              child: AppBackground(
                controller: controller,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Center(
                    child: ClaySurface(
                      radius: 26,
                      depth: 0.9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Vinyl(
                            size: 92,
                            playing: false,
                            reduceMotion: true,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${info.greeting}, ${prefs.displayName}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: clay.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Clay appearance preview',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: clay.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Welcome Greeting & Profile Card
        ClaySurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Greeting & intro',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Currently greeting as “${prefs.displayName}”.',
                style: TextStyle(color: clay.muted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      expanded: true,
                      compact: true,
                      icon: Icons.edit_rounded,
                      label: 'Edit name',
                      onPressed: onEditName,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClayButton(
                      expanded: true,
                      compact: true,
                      primary: false,
                      icon: Icons.play_circle_outline_rounded,
                      label: 'Preview intro',
                      onPressed: onReplayIntro,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Clay Style, Palette & Default Playlist View
        ClaySurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Clay style & palette',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      expanded: true,
                      compact: true,
                      primary: !prefs.darkMode,
                      icon: Icons.wb_sunny_outlined,
                      label: 'Soft Light',
                      onPressed: () => controller.perform(
                        () => controller.setPreferences(
                          prefs.copyWith(darkMode: false),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClayButton(
                      expanded: true,
                      compact: true,
                      primary: prefs.darkMode,
                      icon: Icons.nights_stay_outlined,
                      label: 'Velvet Dark',
                      onPressed: () => controller.perform(
                        () => controller.setPreferences(
                          prefs.copyWith(darkMode: true),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(
                  PlaylistTheme.paletteNames.length,
                  (i) => ClayTap(
                    onTap: () => controller.perform(
                      () =>
                          controller.setPreferences(prefs.copyWith(palette: i)),
                    ),
                    child: ClaySurface(
                      accented: prefs.palette == i,
                      radius: 20,
                      depth: prefs.palette == i ? 0.9 : 0.6,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 3 && prefs.darkMode
                                  ? const Color(0xFFF4F4F6)
                                  : PlaylistTheme.seeds[i],
                              border: Border.all(
                                color: prefs.palette == i
                                    ? clay.onAccent.withValues(alpha: 0.75)
                                    : clay.muted.withValues(alpha: 0.35),
                                width: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            PlaylistTheme.paletteNames[i],
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: prefs.palette == i
                                  ? clay.onAccent
                                  : clay.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Playlist view mode',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: clay.ink,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ViewModeSelector(
                mode: prefs.viewMode,
                onChanged: controller.setViewMode,
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reduce motion'),
                subtitle: const Text('Keep animations still and gentle'),
                value: prefs.reduceMotion,
                onChanged: (v) => controller.perform(
                  () => controller.setPreferences(
                    prefs.copyWith(reduceMotion: v),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Custom Photo Background
        ClaySurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Background photo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Bring a photo, a color, a memory.',
                style: TextStyle(color: clay.muted),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ClayButton(
                    compact: true,
                    onPressed: () => controller.perform(() async {
                      final image = await controller.pickImage();
                      if (image != null) {
                        await controller.setPreferences(
                          prefs.copyWith(background: image),
                        );
                      }
                    }),
                    icon: Icons.add_photo_alternate_outlined,
                    label: prefs.background == null
                        ? 'Choose image'
                        : 'Replace image',
                  ),
                  if (prefs.background != null)
                    ClayButton(
                      compact: true,
                      primary: false,
                      icon: Icons.delete_outline_rounded,
                      label: 'Remove',
                      onPressed: () => controller.perform(
                        () => controller.setPreferences(
                          prefs.copyWith(removeBackground: true),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _PreferenceSlider(
                label: 'Dimming',
                value: prefs.dimming,
                min: .25,
                max: .9,
                format: (v) => '${(v * 100).round()}%',
                onChanged: (v) => controller.perform(
                  () => controller.setPreferences(
                    controller.preferences.copyWith(dimming: v),
                  ),
                ),
              ),
              _PreferenceSlider(
                label: 'Blur',
                value: prefs.blur,
                min: 0,
                max: 20,
                format: (v) => '${v.round()}',
                onChanged: (v) => controller.perform(
                  () => controller.setPreferences(
                    controller.preferences.copyWith(blur: v),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Restore appearance defaults'),
            onPressed: () => controller.perform(
              () => controller.setPreferences(
                Preferences(
                  shuffle: prefs.shuffle,
                  repeat: prefs.repeat,
                  userName: prefs.userName,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreferenceSlider extends StatefulWidget {
  const _PreferenceSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });
  final String label;
  final double value, min, max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  @override
  State<_PreferenceSlider> createState() => _PreferenceSliderState();
}

class _PreferenceSliderState extends State<_PreferenceSlider> {
  double? draft;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            widget.format(draft ?? widget.value),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      Slider(
        value: draft ?? widget.value,
        min: widget.min,
        max: widget.max,
        label: widget.format(draft ?? widget.value),
        onChanged: (v) => setState(() => draft = v),
        onChangeEnd: (v) {
          widget.onChanged(v);
          setState(() => draft = null);
        },
      ),
    ],
  );
}
