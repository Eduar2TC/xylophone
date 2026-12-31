import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/result_image.dart';
import 'package:xylophone/core/helpers/sharing.dart';
import 'package:xylophone/core/helpers/star_records.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melody_button.dart';
import 'package:xylophone/ui/widgets/result_button_styles.dart';

/// Crea la imagen del resultado y abre el menú de compartir.
class ShareResultButton extends StatefulWidget {
  const ShareResultButton({
    super.key,
    required this.melody,
    required this.isFallingNotes,
    required this.stars,
    required this.mistakes,
  });

  final Melody melody;
  final bool isFallingNotes;
  final int stars;
  final int mistakes;

  @override
  State<ShareResultButton> createState() => _ShareResultButtonState();
}

class _ShareResultButtonState extends State<ShareResultButton> {
  bool _isSharing = false;
  bool _hasFailed = false;

  Future<void> _share() async {
    final locale = AppLocalizations.of(context)!;
    final title = melodyName(locale, widget.melody);
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final naming = context.read<NoteNamingProvider>().naming;
    final modeName = widget.isFallingNotes
        ? locale.falling_notes
        : locale.follow_the_light;
    final image = ResultImage(
      melody: widget.melody,
      title: title,
      subtitle: '$modeName · ${locale.lesson_mistakes(widget.mistakes)}',
      challenge: widget.stars == maxStars
          ? locale.share_challenge_perfect
          : locale.share_challenge,
      appName: locale.app_name,
      stars: widget.stars,
      isFallingNotes: widget.isFallingNotes,
      notes: {
        for (final note in context.read<NotesProvider>().allNotes)
          note.sound: (color: note.color, label: naming.labelFor(note.name)),
      },
      theme: Theme.of(context),
    );

    setState(() {
      _isSharing = true;
      _hasFailed = false;
    });
    var hasFailed = false;
    try {
      await Sharing.sharePng(
        await image.toPng(),
        fileName: '${locale.app_name.toLowerCase()}_${widget.melody.name}.png',
        text: locale.share_message(widget.stars, title, locale.app_name),
        origin: origin,
      );
    } catch (e) {
      debugPrint('Error compartiendo el resultado: $e');
      hasFailed = true;
    }
    if (!mounted) return;
    setState(() {
      _isSharing = false;
      _hasFailed = hasFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: ResultButtonStyles.secondary(context),
          // Desactivado mientras se prepara, para no abrir dos menús.
          onPressed: _isSharing ? null : _share,
          icon: const Icon(Icons.share),
          label: Text(locale.share),
        ),
        if (_hasFailed)
          Text(locale.share_error, textAlign: TextAlign.center),
      ],
    );
  }
}
