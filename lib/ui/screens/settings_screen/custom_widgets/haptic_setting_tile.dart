import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/helpers/system_haptics.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';

/// Ajuste de vibración. Avisa si el teléfono la tiene bloqueada.
class HapticSettingTile extends StatefulWidget {
  const HapticSettingTile({super.key});

  @override
  State<HapticSettingTile> createState() => _HapticSettingTileState();
}

class _HapticSettingTileState extends State<HapticSettingTile> {
  late final AppLifecycleListener _lifecycleListener;
  bool _systemEnabled = true;

  @override
  void initState() {
    super.initState();
    // Se vuelve a consultar al regresar de los ajustes del teléfono.
    _lifecycleListener = AppLifecycleListener(onResume: _checkSystem);
    _checkSystem();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _checkSystem() async {
    final enabled = await SystemHaptics.isEnabled();
    if (mounted) setState(() => _systemEnabled = enabled);
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = context.watch<FeedbackSettingsProvider>();

    return ListTile(
      leading: Icon(Icons.vibration, color: theme.iconTheme.color),
      title: Text(locale.vibration, style: theme.textTheme.bodyLarge),
      subtitle: settings.hapticEnabled && !_systemEnabled
          ? Text(
              locale.vibration_blocked_by_system,
              style: theme.textTheme.bodyMedium,
            )
          : null,
      trailing: Switch(
        value: settings.hapticEnabled,
        onChanged: settings.setHapticEnabled,
        activeThumbColor: theme.colorScheme.primary,
      ),
    );
  }
}
