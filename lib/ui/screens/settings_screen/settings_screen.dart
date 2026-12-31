import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/animation_settings_provider.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';
import 'package:xylophone/providers/locale_provider.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _themeName(AppLocalizations locale, AppTheme theme) => switch (theme) {
        AppTheme.system => locale.theme_system,
        AppTheme.light => locale.theme_light,
        AppTheme.dark => locale.theme_dark,
        AppTheme.ocean => locale.theme_ocean,
        AppTheme.charcoal => locale.theme_charcoal,
      };

  @override
  Widget build(BuildContext context) {
    final LocaleProvider localeProvider = Provider.of<LocaleProvider>(context);
    final AppLocalizations locale = AppLocalizations.of(context)!;
    // Idioma que se está mostrando, elegido por el usuario o por el dispositivo.
    final Locale currentLocale = Localizations.localeOf(context);
    final NotesProvider notesProvider = Provider.of<NotesProvider>(context);
    final ThemeProvider themeProvider = Provider.of<ThemeProvider>(context);
    final AnimationSettingsProvider animationSettingsProvider = Provider.of<AnimationSettingsProvider>(context);
    final FeedbackSettingsProvider feedbackSettingsProvider = Provider.of<FeedbackSettingsProvider>(context);
    final NoteNamingProvider noteNamingProvider = Provider.of<NoteNamingProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        title: Text(
          locale.settings,
          style: theme.textTheme.titleLarge?.copyWith(
            fontFamily: 'MetronicProBold',
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            locale.appearance,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          ListTile(
            leading: Icon(Icons.brightness_6, color: theme.iconTheme.color),
            title: Text(
              locale.theme,
              style: theme.textTheme.bodyLarge,
            ),
            subtitle: Text(
              _themeName(locale, themeProvider.currentTheme),
              style: theme.textTheme.bodyMedium,
            ),
            trailing: DropdownButton<AppTheme>(
              value: themeProvider.currentTheme,
              dropdownColor: theme.dialogTheme.backgroundColor,
              style: theme.textTheme.bodyLarge,
              items: AppTheme.values.map((themeValue) {
                return DropdownMenuItem(
                  value: themeValue,
                  child: Text(_themeName(locale, themeValue)),
                );
              }).toList(),
              onChanged: (newTheme) {
                if (newTheme != null) themeProvider.setTheme(newTheme);
              },
            ),
          ),
          ListTile(
            leading: Icon(Icons.abc, color: theme.iconTheme.color),
            title: Text(
              locale.note_names,
              style: theme.textTheme.bodyLarge,
            ),
            trailing: DropdownButton<NoteNaming>(
              value: noteNamingProvider.naming,
              dropdownColor: theme.dialogTheme.backgroundColor,
              style: theme.textTheme.bodyLarge,
              items: [
                for (final naming in NoteNaming.values)
                  DropdownMenuItem(value: naming, child: Text(naming.example)),
              ],
              onChanged: (naming) {
                if (naming != null) noteNamingProvider.setNaming(naming);
              },
            ),
          ),
          ListTile(
            leading: Icon(Icons.piano, color: theme.iconTheme.color),
            title: Text(
              locale.note_count,
              style: theme.textTheme.bodyLarge,
            ),
            trailing: DropdownButton<NoteRange>(
              value: notesProvider.range,
              dropdownColor: theme.dialogTheme.backgroundColor,
              style: theme.textTheme.bodyLarge,
              items: [
                for (final range in NoteRange.values)
                  DropdownMenuItem(value: range, child: Text('${range.count}')),
              ],
              onChanged: (range) {
                if (range != null) notesProvider.setRange(range);
              },
            ),
          ),
          Text(
            locale.notes_colors,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(notesProvider.notes.length + 1, (index) {
                if (index < notesProvider.notes.length) {
                  final note = notesProvider.notes[index];
                  final noteLabel = noteNamingProvider.naming.labelFor(note.name);
                  return GestureDetector(
                    onTap: () {
                      Color pickerColor = note.color;
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text(locale.choose_color_for_note(noteLabel)),
                            content: SingleChildScrollView(
                              child: Theme(
                                data: theme.copyWith(
                                  textTheme: theme.textTheme.copyWith(
                                    titleMedium: theme.textTheme.bodyLarge,
                                  ),
                                  iconTheme: theme.iconTheme.copyWith(
                                    color: theme.textTheme.bodyLarge?.color,
                                  ),
                                  canvasColor: theme.dialogTheme.backgroundColor,
                                ),
                                child: ColorPicker(
                                  pickerColor: pickerColor,
                                  pickerAreaBorderRadius: BorderRadius.circular(12),
                                  onColorChanged: (color) {
                                    pickerColor = color;
                                  },
                                  enableAlpha: false,
                                  pickerAreaHeightPercent: 0.8,
                                ),
                              ),
                            ),
                            actions: [
                              TextButton(
                                child: Text(locale.ok),
                                onPressed: () {
                                  notesProvider.updateNoteColor(note.sound, pickerColor);
                                  Navigator.of(context).pop();
                                },
                              ),
                              TextButton(
                                child: Text(locale.cancel),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 32),
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: note.color,
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: theme.iconTheme.color ?? Colors.white,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          noteLabel,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  return GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text(locale.reset_colors),
                            content: Text(locale.are_you_sure_you_want_to_reset_the_colors_of_the_notes),
                            actions: [
                              TextButton(
                                child: Text(locale.cancel),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              TextButton(
                                child: Text(locale.ok),
                                onPressed: () {
                                  notesProvider.resetColors();
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.iconTheme.color ?? Colors.white,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.refresh,
                          color: theme.iconTheme.color,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                }
              }),
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: theme.dividerColor),
          // La vibración es el único ajuste de esta sección.
          if (feedbackSettingsProvider.hapticAvailable) ...[
            Text(
              locale.functionality,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            ListTile(
              leading: Icon(Icons.vibration, color: theme.iconTheme.color),
              title: Text(
                locale.vibration,
                style: theme.textTheme.bodyLarge,
              ),
              trailing: Switch(
                value: feedbackSettingsProvider.hapticEnabled,
                onChanged: feedbackSettingsProvider.setHapticEnabled,
              ),
            ),
            const SizedBox(height: 8),
            Divider(color: theme.dividerColor),
          ],
          Text(
            locale.animations,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          ListView(
            shrinkWrap: true, 
            physics: const NeverScrollableScrollPhysics(), 
            children: [
              ListTile(
                leading: Icon(Icons.text_fields, color: theme.iconTheme.color),
                title: Text(
                  locale.note_label_animation,
                  style: theme.textTheme.bodyLarge,
                ),
                trailing: Switch(
                  value: animationSettingsProvider.labelAnimationEnabled,
                  onChanged: (value) {
                    animationSettingsProvider.setLabelAnimationEnabled(value);
                  },
                ),
              ),
              ListTile(
                leading: Icon(Icons.animation, color: theme.iconTheme.color),
                title: Text(
                  locale.particles,
                  style: theme.textTheme.bodyLarge,
                ),
                trailing: Switch(
                  value: animationSettingsProvider.particlesEnabled,
                  onChanged: (value) {
                    animationSettingsProvider.setParticlesEnabled(value);
                  },
                ),
              ),
              ListTile(
                leading: Icon(Icons.waves, color: theme.iconTheme.color),
                title: Text(
                  locale.vibration_animation,
                  style: theme.textTheme.bodyLarge,
                ),
                trailing: Switch(
                  value: animationSettingsProvider.vibrationAnimationEnabled,
                  onChanged: (value) {
                    animationSettingsProvider.setVibrationAnimationEnabled(value);
                  },
                ),
              ),
          ]),
          Divider(color: theme.dividerColor),
          Text(
            locale.other,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          ListTile(
            leading: Icon(Icons.language, color: theme.iconTheme.color),
            title: Text(
              locale.language,
              style: theme.textTheme.bodyLarge,
            ),
            subtitle: Text(
              currentLocale.languageCode == 'en' ? locale.english : locale.spanish,
              style: theme.textTheme.bodyMedium,
            ),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text(locale.language),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioGroup<Locale>(
                          groupValue: currentLocale,
                          onChanged: (Locale? value) {
                            if (value != null) {
                              localeProvider.setLocale(value);
                              Navigator.of(context).pop();
                            }
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RadioListTile<Locale>(
                                fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return Theme.of(context).colorScheme.primary;
                                  }
                                  return Theme.of(context).unselectedWidgetColor;
                                }),
                                title: Text(
                                  locale.english,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                value: const Locale('en'),
                              ),
                              RadioListTile<Locale>(
                                fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return Theme.of(context).colorScheme.primary;
                                  }
                                  return Theme.of(context).unselectedWidgetColor;
                                }),
                                title: Text(
                                  locale.spanish,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                value: const Locale('es'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.info, color: theme.iconTheme.color),
            title: Text(
              locale.about,
              style: theme.textTheme.bodyLarge,
            ),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: AppLocalizations.of(context)!.app_name,
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.music_note, size: 40),
                children: [
                  Text(locale.about_description, style: theme.textTheme.bodyLarge),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
