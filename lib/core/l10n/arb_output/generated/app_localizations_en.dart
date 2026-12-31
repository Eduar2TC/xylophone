// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_name => 'XyloTapp';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get options => 'Options';

  @override
  String get functionality => 'Functionality';

  @override
  String get vibration => 'Vibrate on touch';

  @override
  String get about => 'About';

  @override
  String get contact => 'Contact';

  @override
  String get privacy_policy => 'Privacy Policy';

  @override
  String get terms_of_service => 'Terms of Service';

  @override
  String get version => 'Version';

  @override
  String get language => 'Language';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get notes_colors => 'Note colors';

  @override
  String choose_color_for_note(String note) {
    return 'Choose color for note $note';
  }

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get reset_colors => 'Reset colors?';

  @override
  String get are_you_sure_you_want_to_reset_the_colors_of_the_notes =>
      'Are you sure you want to reset the colors of the notes?';

  @override
  String get note_label_animation => 'Overlay label animation';

  @override
  String get other => 'Other';

  @override
  String get particles => 'Particles';

  @override
  String get vibration_animation => 'Shake the note';

  @override
  String get animations => 'Animations';

  @override
  String get about_description => 'A colorful xylophone to play and customize.';

  @override
  String get theme_system => 'System';

  @override
  String get theme_light => 'Light';

  @override
  String get theme_dark => 'Dark';

  @override
  String get theme_ocean => 'Ocean';

  @override
  String get theme_charcoal => 'Charcoal';

  @override
  String get note_names => 'Note names';

  @override
  String get more_notes => 'More notes';

  @override
  String get fewer_notes => 'Fewer notes';

  @override
  String get play_melody => 'Play a melody';

  @override
  String get melodies_hint => 'Learn songs and play';

  @override
  String get stop_melody => 'Stop the melody';

  @override
  String get melody_twinkle => 'Twinkle Twinkle Little Star';

  @override
  String get melody_mary => 'Mary Had a Little Lamb';

  @override
  String get melody_frere_jacques => 'Frère Jacques';

  @override
  String get melody_ode_to_joy => 'Ode to Joy';

  @override
  String get melody_jingle_bells => 'Jingle Bells';

  @override
  String get melody_cucaracha => 'La Cucaracha';

  @override
  String get listen => 'Listen';

  @override
  String get follow_the_light => 'Follow the light';

  @override
  String get falling_notes => 'Falling notes';

  @override
  String get lesson_retry_title => 'Try again!';

  @override
  String get stop_lesson => 'Stop practicing';

  @override
  String get lesson_done_title => 'Well done!';

  @override
  String lesson_done_message(String melody) {
    return 'You played $melody.';
  }

  @override
  String get repeat => 'Play again';

  @override
  String get share => 'Share';

  @override
  String get share_challenge => 'Can you beat me?';

  @override
  String get share_challenge_perfect => 'Three stars! And you?';

  @override
  String get share_error => 'The image could not be shared.';

  @override
  String share_message(int count, String melody, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return 'I got $_temp0 on $melody with $app!';
  }

  @override
  String get close => 'Close';

  @override
  String lesson_mistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'No mistakes',
    );
    return '$_temp0';
  }

  @override
  String lesson_stars(int count) {
    return '$count of 3 stars';
  }
}
