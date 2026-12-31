import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../strings.dart';
import '../theme.dart';

/// The permissions, one after the other, each with its reason.
class SetupScreen extends StatelessWidget {
  const SetupScreen(this.device, {super.key});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final s = device.status;
    final str = Strings(device.prefs?.uiLang ?? 'ckb');
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(gutter, 32, gutter, 24),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => device.set('uiLang', str.ckb ? 'en' : 'ckb'),
                      child: Text(str.ckb ? 'English' : 'کوردی'),
                    ),
                  ),
                  Text(str.setupTitle, style: t.displaySmall),
                  const SizedBox(height: 12),
                  Text(str.setupIntro, style: t.bodyLarge!.copyWith(color: c.onSurfaceVariant)),
                  const SizedBox(height: 28),
                  SetupSteps(device),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: s.microphone && s.accessibility ? () => device.set('setupDone', true) : null,
                  child: Text(str.startButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Also shown on the home screen when something was switched off later.
class SetupSteps extends StatelessWidget {
  const SetupSteps(this.device, {super.key, this.onlyMissing = false});

  final Device device;
  final bool onlyMissing;

  @override
  Widget build(BuildContext context) {
    final s = device.status;
    final str = Strings(device.prefs?.uiLang ?? 'ckb');
    final stuck = s.accessibility && !s.running;
    return Panel(
      children: [
        if (!onlyMissing || !s.microphone)
          _Step(
            icon: Icons.mic_none_rounded,
            title: str.micTitle,
            body: str.micBody,
            done: s.microphone,
            doneLabel: str.done,
            action: str.allow,
            onTap: device.askMicrophone,
          ),
        if (!onlyMissing || !s.accessibility || stuck)
          _Step(
            icon: Icons.keyboard_alt_outlined,
            title: str.accessTitle,
            body: stuck ? str.accessStuck : str.accessBody,
            done: s.accessibility && !stuck,
            doneLabel: str.done,
            action: str.openSettings,
            onTap: device.openAccessibility,
            extra: s.accessibility ? null : _Greyed(device),
          ),
        if (!onlyMissing)
          _Step(
            icon: Icons.battery_charging_full_rounded,
            title: str.batteryTitle,
            body: str.batteryBody,
            done: s.battery,
            doneLabel: str.done,
            action: str.allow,
            onTap: device.askBattery,
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.title,
    required this.body,
    required this.done,
    required this.doneLabel,
    required this.action,
    required this.onTap,
    this.extra,
  });

  final IconData icon;
  final String title, body, doneLabel, action;
  final bool done;
  final VoidCallback onTap;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: done ? c.onSurfaceVariant : c.onSurface),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant)),
                if (!done) ...[
                  const SizedBox(height: 12),
                  FilledButton(onPressed: onTap, child: Text(action)),
                  ?extra,
                ],
              ],
            ),
          ),
          if (done)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Icon(Icons.check_circle_rounded, color: accent, semanticLabel: doneLabel),
            ),
        ],
      ),
    );
  }
}

/// Android 13 and later block accessibility for apps that did not come from a store.
class _Greyed extends StatelessWidget {
  const _Greyed(this.device);

  final Device device;

  @override
  Widget build(BuildContext context) {
    final str = Strings(device.prefs?.uiLang ?? 'ckb');
    return TextButton(
      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12), alignment: AlignmentDirectional.centerStart),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) {
          final t = Theme.of(context).textTheme;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(str.restrictedTitle, style: t.headlineSmall),
                  const SizedBox(height: 12),
                  Text(str.restrictedBody, style: t.bodyLarge),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      device.openAppInfo();
                    },
                    child: Text(str.openAppInfo),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      child: Text(str.cantSwitchOn, style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
    );
  }
}
