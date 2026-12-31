import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../strings.dart';
import '../theme.dart';
import 'settings.dart';
import 'setup.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen(this.device, {super.key});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final p = device.prefs!;
    final str = Strings(p.uiLang);
    final h = device.history;
    return Scaffold(
      appBar: AppBar(
        title: Text(str.appName),
        actions: [
          IconButton(
            tooltip: str.settings,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SettingsScreen(device))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: gutter),
              sliver: SliverList.list(
                children: [
                  const SizedBox(height: 8),
                  if (!device.status.ready) ...[
                    Text(str.needsHelp, style: t.titleMedium),
                    const SizedBox(height: 12),
                    SetupSteps(device, onlyMissing: true),
                  ] else
                    Panel(
                      children: [
                        SwitchListTile(
                          contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 6),
                          title: Text(p.enabled ? str.micOn : str.micOff, style: t.titleMedium),
                          subtitle: Text(
                            p.enabled ? str.micOnSub : str.micOffSub,
                            style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                          ),
                          value: p.enabled,
                          onChanged: (v) => device.set('enabled', v),
                        ),
                      ],
                    ),
                  Heading(str.dialectHeading),
                  _DialectSwitch(device: device, str: str),
                  Heading(str.tryIt),
                  _TryIt(str: str, isRtlField: p.languages.length == 1 && p.languages.first == 'ku-Sorani' || str.ckb),
                  Heading(
                    str.recent,
                    trailing: h.isEmpty ? null : TextButton(onPressed: () => _clear(context, str), child: Text(str.clear)),
                  ),
                  if (h.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        p.keepHistory ? str.recentEmpty : str.recentOff,
                        style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 32),
              sliver: SliverList.separated(
                itemCount: h.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, i) => _Entry(h[i], device, str, key: ValueKey(h[i].id)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clear(BuildContext context, Strings str) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(str.clearTitle),
        content: Text(str.clearBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(str.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(str.clear)),
        ],
      ),
    );
    if (yes ?? false) await device.clearHistory();
  }
}

class _DialectSwitch extends StatelessWidget {
  const _DialectSwitch({required this.device, required this.str});

  final Device device;
  final Strings str;

  @override
  Widget build(BuildContext context) {
    final chosen = device.prefs!.languages.toSet();
    final selected = chosen.length == 1 && chosen.contains('ku-Sorani')
        ? 'sorani'
        : chosen.length == 1 && chosen.contains('ku-Kurmanji')
        ? 'kurmanji'
        : chosen.contains('ku-Sorani') && chosen.contains('ku-Kurmanji') && chosen.length == 2
        ? 'auto'
        : 'custom';
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<String>(
          showSelectedIcon: false,
          selected: selected == 'custom' ? <String>{} : {selected},
          emptySelectionAllowed: true,
          onSelectionChanged: (s) {
            if (s.isEmpty) return;
            final mode = s.first;
            final langs = switch (mode) {
              'sorani' => ['ku-Sorani'],
              'kurmanji' => ['ku-Kurmanji'],
              _ => ['ku-Sorani', 'ku-Kurmanji'],
            };
            device.set('languages', langs);
          },
          segments: [
            ButtonSegment(value: 'sorani', label: Text(str.dialectSorani, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ButtonSegment(value: 'kurmanji', label: Text(str.dialectKurmanji, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ButtonSegment(value: 'auto', label: Text(str.dialectAuto, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(str.dialectHint, style: t.bodySmall!.copyWith(color: c.onSurfaceVariant)),
        ),
      ],
    );
  }
}

class _TryIt extends StatefulWidget {
  const _TryIt({required this.str, required this.isRtlField});

  final Strings str;
  final bool isRtlField;

  @override
  State<_TryIt> createState() => _TryItState();
}

class _TryItState extends State<_TryIt> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _text,
        minLines: 3,
        maxLines: 8,
        textDirection: widget.isRtlField ? TextDirection.rtl : TextDirection.ltr,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: widget.str.tryHint,
          hintMaxLines: 3,
          suffixIcon: ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, v, _) => v.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(tooltip: widget.str.clear, icon: const Icon(Icons.close_rounded, size: 20), onPressed: _text.clear),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
        child: Text(
          widget.str.tryTip,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    ],
  );
}

class _Entry extends StatelessWidget {
  const _Entry(this.d, this.device, this.str, {super.key});

  final Dictation d;
  final Device device;
  final Strings str;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(d.id),
      background: ColoredBox(color: c.outlineVariant),
      onDismissed: (_) => device.removeHistory(d.id),
      child: InkWell(
        onTap: () {
          Clipboard.setData(ClipboardData(text: d.text));
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(str.copied)));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.text,
                      style: t.bodyLarge,
                      textDirection: d.isRtl ? TextDirection.rtl : TextDirection.ltr,
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [_when(context, d.at, str), if (d.app.isNotEmpty) d.app].join('، '),
                      style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, top: 2),
                child: Icon(Icons.copy_rounded, size: 18, color: c.onSurfaceVariant, semanticLabel: str.copy),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _when(BuildContext context, DateTime at, Strings str) {
    final l = MaterialLocalizations.of(context);
    final time = l.formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));
    final now = DateTime.now();
    final days = DateTime(now.year, now.month, now.day).difference(DateTime(at.year, at.month, at.day)).inHours / 24;
    return switch (days.round()) {
      0 => time,
      1 => '${str.yesterday} $time',
      _ => '${l.formatShortMonthDay(at)} $time',
    };
  }
}
