import 'package:flutter/material.dart';

import '../services/sound_settings.dart';
import '../theme/app_theme.dart';

/// A settings row showing the tone used for [slot]. Tapping it opens the
/// system sound picker; the play button previews the tone.
class SoundTile extends StatelessWidget {
  const SoundTile({required this.slot, super.key});

  final SoundSlot slot;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: SoundSettings.instance,
    builder: (context, _) {
      final tone = SoundSettings.instance.toneFor(slot);
      return ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        leading: Icon(
          tone.isSilent ? Icons.volume_off_rounded : Icons.music_note_rounded,
          color: green,
        ),
        title: Text(
          slot.label,
          style: const TextStyle(
            color: ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          TonePicker.isSupported ? tone.title : 'Device default sound',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        trailing: TonePicker.isSupported && !tone.isSilent
            ? IconButton(
                tooltip: 'Play',
                icon: const Icon(Icons.play_circle_outline, color: green),
                onPressed: () => TonePicker.preview(tone),
              )
            : null,
        onTap: TonePicker.isSupported
            ? () async {
                final picked = await TonePicker.pick(
                  title: '${slot.label} sound',
                  current: tone,
                );
                if (picked != null) {
                  await SoundSettings.instance.setTone(slot, picked);
                }
              }
            : null,
      );
    },
  );
}

/// A card listing [slots] so the user can set each tone.
class SoundSettingsCard extends StatelessWidget {
  const SoundSettingsCard({
    required this.slots,
    this.title = 'Sounds',
    super.key,
  });

  final List<SoundSlot> slots;
  final String title;

  @override
  Widget build(BuildContext context) => Material(
    // ListTiles need a Material ancestor for their ink; stay transparent so
    // the card's own background shows through.
    type: MaterialType.transparency,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          TonePicker.isSupported
              ? 'Tap to choose any alarm, ringtone or notification sound on your phone.'
              : 'Custom tones can be chosen on Android.',
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        for (final slot in slots) SoundTile(slot: slot),
      ],
    ),
  );
}
