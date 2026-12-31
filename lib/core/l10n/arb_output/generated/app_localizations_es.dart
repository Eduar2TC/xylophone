// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get app_name => 'XiloTapp';

  @override
  String get settings => 'Configuración';

  @override
  String get appearance => 'Apariencia';

  @override
  String get theme => 'Tema';

  @override
  String get options => 'Opciones';

  @override
  String get functionality => 'Funcionalidad';

  @override
  String get vibration => 'Vibración al tocar';

  @override
  String get about => 'Acerca de';

  @override
  String get contact => 'Contacto';

  @override
  String get privacy_policy => 'Política de Privacidad';

  @override
  String get terms_of_service => 'Términos de Servicio';

  @override
  String get version => 'Versión';

  @override
  String get language => 'Idioma';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'Inglés';

  @override
  String get notes_colors => 'Colores de las notas';

  @override
  String choose_color_for_note(String note) {
    return 'Elige color para la nota $note';
  }

  @override
  String get ok => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reset_colors => '¿Restablecer colores?';

  @override
  String get are_you_sure_you_want_to_reset_the_colors_of_the_notes =>
      '¿Estás seguro de que deseas restablecer los colores de las notas?';

  @override
  String get note_label_animation => 'Animación de letra de la nota';

  @override
  String get other => 'Otro';

  @override
  String get particles => 'Partículas';

  @override
  String get vibration_animation => 'Sacudir la nota';

  @override
  String get animations => 'Animaciones';

  @override
  String get about_description =>
      'Un xilófono de colores para tocar y personalizar.';

  @override
  String get theme_system => 'Sistema';

  @override
  String get theme_light => 'Claro';

  @override
  String get theme_dark => 'Oscuro';

  @override
  String get theme_ocean => 'Océano';

  @override
  String get theme_charcoal => 'Carbón';

  @override
  String get note_names => 'Nombres de las notas';

  @override
  String get more_notes => 'Más notas';

  @override
  String get fewer_notes => 'Menos notas';

  @override
  String get play_melody => 'Tocar una melodía';

  @override
  String get melodies_hint => 'Aprende canciones y juega';

  @override
  String get stop_melody => 'Detener la melodía';

  @override
  String get melody_twinkle => 'Estrellita, ¿dónde estás?';

  @override
  String get melody_mary => 'María tenía un corderito';

  @override
  String get melody_frere_jacques => 'Martinillo';

  @override
  String get melody_ode_to_joy => 'Himno de la Alegría';

  @override
  String get melody_jingle_bells => 'Jingle Bells';

  @override
  String get melody_cucaracha => 'La Cucaracha';

  @override
  String get listen => 'Escuchar';

  @override
  String get follow_the_light => 'Seguir la luz';

  @override
  String get falling_notes => 'Notas que caen';

  @override
  String get lesson_retry_title => '¡Inténtalo otra vez!';

  @override
  String get stop_lesson => 'Terminar la práctica';

  @override
  String get lesson_done_title => '¡Muy bien!';

  @override
  String lesson_done_message(String melody) {
    return 'Has tocado «$melody».';
  }

  @override
  String get repeat => 'Repetir';

  @override
  String get share => 'Compartir';

  @override
  String get share_challenge => '¿Puedes superarme?';

  @override
  String get share_challenge_perfect => '¡Tres estrellas! ¿Y tú?';

  @override
  String get share_error => 'No se pudo compartir la imagen.';

  @override
  String share_message(int count, String melody, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas',
      one: '1 estrella',
    );
    return '¡He conseguido $_temp0 en $melody con $app!';
  }

  @override
  String get close => 'Cerrar';

  @override
  String lesson_mistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fallos',
      one: '1 fallo',
      zero: 'Sin fallos',
    );
    return '$_temp0';
  }

  @override
  String lesson_stars(int count) {
    return '$count de 3 estrellas';
  }
}
