import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'XyloTapp'**
  String get app_name;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @functionality.
  ///
  /// In en, this message translates to:
  /// **'Functionality'**
  String get functionality;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on touch'**
  String get vibration;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy_policy;

  /// No description provided for @terms_of_service.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get terms_of_service;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @notes_colors.
  ///
  /// In en, this message translates to:
  /// **'Note colors'**
  String get notes_colors;

  /// No description provided for @choose_color_for_note.
  ///
  /// In en, this message translates to:
  /// **'Choose color for note {note}'**
  String choose_color_for_note(String note);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset_colors.
  ///
  /// In en, this message translates to:
  /// **'Reset colors?'**
  String get reset_colors;

  /// No description provided for @are_you_sure_you_want_to_reset_the_colors_of_the_notes.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset the colors of the notes?'**
  String get are_you_sure_you_want_to_reset_the_colors_of_the_notes;

  /// No description provided for @note_label_animation.
  ///
  /// In en, this message translates to:
  /// **'Overlay label animation'**
  String get note_label_animation;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @particles.
  ///
  /// In en, this message translates to:
  /// **'Particles'**
  String get particles;

  /// No description provided for @vibration_animation.
  ///
  /// In en, this message translates to:
  /// **'Shake the note'**
  String get vibration_animation;

  /// No description provided for @animations.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get animations;

  /// No description provided for @about_description.
  ///
  /// In en, this message translates to:
  /// **'A colorful xylophone to play and customize.'**
  String get about_description;

  /// No description provided for @theme_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get theme_system;

  /// No description provided for @theme_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get theme_light;

  /// No description provided for @theme_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get theme_dark;

  /// No description provided for @theme_ocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get theme_ocean;

  /// No description provided for @theme_charcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get theme_charcoal;

  /// No description provided for @note_names.
  ///
  /// In en, this message translates to:
  /// **'Note names'**
  String get note_names;

  /// No description provided for @more_notes.
  ///
  /// In en, this message translates to:
  /// **'More notes'**
  String get more_notes;

  /// No description provided for @fewer_notes.
  ///
  /// In en, this message translates to:
  /// **'Fewer notes'**
  String get fewer_notes;

  /// No description provided for @play_melody.
  ///
  /// In en, this message translates to:
  /// **'Play a melody'**
  String get play_melody;

  /// No description provided for @melodies_hint.
  ///
  /// In en, this message translates to:
  /// **'Learn songs and play'**
  String get melodies_hint;

  /// No description provided for @stop_melody.
  ///
  /// In en, this message translates to:
  /// **'Stop the melody'**
  String get stop_melody;

  /// No description provided for @melody_twinkle.
  ///
  /// In en, this message translates to:
  /// **'Twinkle Twinkle Little Star'**
  String get melody_twinkle;

  /// No description provided for @melody_mary.
  ///
  /// In en, this message translates to:
  /// **'Mary Had a Little Lamb'**
  String get melody_mary;

  /// No description provided for @melody_frere_jacques.
  ///
  /// In en, this message translates to:
  /// **'Frère Jacques'**
  String get melody_frere_jacques;

  /// No description provided for @melody_ode_to_joy.
  ///
  /// In en, this message translates to:
  /// **'Ode to Joy'**
  String get melody_ode_to_joy;

  /// No description provided for @melody_jingle_bells.
  ///
  /// In en, this message translates to:
  /// **'Jingle Bells'**
  String get melody_jingle_bells;

  /// No description provided for @melody_cucaracha.
  ///
  /// In en, this message translates to:
  /// **'La Cucaracha'**
  String get melody_cucaracha;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @follow_the_light.
  ///
  /// In en, this message translates to:
  /// **'Follow the light'**
  String get follow_the_light;

  /// No description provided for @falling_notes.
  ///
  /// In en, this message translates to:
  /// **'Falling notes'**
  String get falling_notes;

  /// No description provided for @lesson_retry_title.
  ///
  /// In en, this message translates to:
  /// **'Try again!'**
  String get lesson_retry_title;

  /// No description provided for @stop_lesson.
  ///
  /// In en, this message translates to:
  /// **'Stop practicing'**
  String get stop_lesson;

  /// No description provided for @lesson_done_title.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get lesson_done_title;

  /// No description provided for @lesson_done_message.
  ///
  /// In en, this message translates to:
  /// **'You played {melody}.'**
  String lesson_done_message(String melody);

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get repeat;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @share_challenge.
  ///
  /// In en, this message translates to:
  /// **'Can you beat me?'**
  String get share_challenge;

  /// No description provided for @share_challenge_perfect.
  ///
  /// In en, this message translates to:
  /// **'Three stars! And you?'**
  String get share_challenge_perfect;

  /// No description provided for @share_error.
  ///
  /// In en, this message translates to:
  /// **'The image could not be shared.'**
  String get share_error;

  /// No description provided for @share_message.
  ///
  /// In en, this message translates to:
  /// **'I got {count, plural, =1{1 star} other{{count} stars}} on {melody} with {app}!'**
  String share_message(int count, String melody, String app);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @lesson_mistakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mistakes} =1{1 mistake} other{{count} mistakes}}'**
  String lesson_mistakes(int count);

  /// No description provided for @lesson_stars.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 stars'**
  String lesson_stars(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
