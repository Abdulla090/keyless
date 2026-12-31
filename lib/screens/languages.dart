import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../strings.dart';
import '../theme.dart';

/// Choosing languages. One that is not on the phone yet is downloaded, together with the others in its pack.
class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen(this.device, {super.key});

  final Device device;

  @override
  State<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  String _find = '';

  Device get device => widget.device;

  void _toggle(Pack p, Language l, bool on, Strings str) {
    final chosen = device.prefs!.languages;
    final next = on ? [...chosen, l.code] : ([...chosen]..remove(l.code));
    if (next.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(str.keepOneLang)));
      return;
    }
    device.set('languages', next);
    if (on && !p.installed) device.download(p);
  }

  static int _rank(Language l) => switch (l.code) {
    'ku-Sorani' => 0,
    'ku-Kurmanji' => 1,
    'en' => 2,
    'ar' || 'ar-IQ' => 3,
    'fa' => 4,
    'tr' => 5,
    _ => 10,
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: device,
      builder: (context, _) {
        final str = Strings(device.prefs!.uiLang);
        final chosen = device.prefs!.languages;
        final rows = [
          for (final p in device.packs)
            for (final l in p.languages)
              if ('${l.name} ${l.native} ${l.code}'.toLowerCase().contains(_find.toLowerCase())) (p, l),
        ]..sort((a, b) {
          final r = _rank(a.$2).compareTo(_rank(b.$2));
          return r != 0 ? r : a.$2.name.compareTo(b.$2.name);
        });
        final mine = [for (final r in rows) if (chosen.contains(r.$2.code)) r];
        final rest = [for (final r in rows) if (!chosen.contains(r.$2.code)) r];
        final spare = [for (final p in device.packs) if (p.installed && !p.bundled && !p.languages.any((l) => chosen.contains(l.code))) p];
        return Scaffold(
          appBar: AppBar(title: Text(str.languages)),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(gutter, 4, gutter, 0),
                sliver: SliverList.list(
                  children: [
                    Text(
                      chosen.length > 1 ? str.languagesMulti : str.languagesOne,
                      style: t.bodyLarge!.copyWith(color: c.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (v) => setState(() => _find = v),
                      autocorrect: false,
                      decoration: InputDecoration(hintText: str.findLanguage, prefixIcon: const Icon(Icons.search_rounded)),
                    ),
                    if (mine.isNotEmpty) ...[
                      Heading(str.yours),
                      Panel(children: [for (final (p, l) in mine) _row(p, l, true, str)]),
                    ],
                    if (rest.isNotEmpty) Heading(str.allLanguages),
                    if (rows.isEmpty) Padding(padding: const EdgeInsets.only(top: 24), child: Text(str.noLanguage(_find), style: t.bodyLarge)),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: gutter),
                sliver: SliverList.separated(
                  itemCount: rest.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) => _row(rest[i].$1, rest[i].$2, false, str),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 32 + MediaQuery.paddingOf(context).bottom),
                sliver: SliverList.list(
                  children: [
                    if (spare.isNotEmpty && _find.isEmpty) ...[
                      Heading(str.unusedPacks),
                      Panel(
                        children: [
                          for (final p in spare)
                            ListTile(
                              contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
                              title: Text(p.languages.map((l) => l.name).join(', '), style: t.bodyLarge),
                              subtitle: Text(_size(p.bytes)),
                              trailing: IconButton(
                                tooltip: str.delete,
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => device.removePack(p),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(Pack p, Language l, bool on, Strings str) {
    final t = Theme.of(context).textTheme;
    final got = p.got;
    final state = switch (p) {
      Pack(got: final g?) => str.downloading((100 * g / p.bytes).floor()),
      Pack(bundled: true) => str.builtInOffline,
      Pack(installed: true) => null,
      _ when on => str.notOnPhone,
      _ => _size(p.bytes),
    };
    final title = str.ckb && l.native.isNotEmpty ? l.native : l.name;
    final alt = str.ckb && l.native != l.name ? l.name : (l.native != l.name ? l.native : null);
    final about = [?alt, ?state].join('  ·  ');
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          CheckboxListTile(
            contentPadding: EdgeInsetsDirectional.fromSTEB(on ? 16 : 4, 2, on ? 12 : 0, 2),
            title: Text(title, style: t.titleMedium),
            subtitle: about.isEmpty ? null : Text(about),
            value: on,
            onChanged: (v) => _toggle(p, l, v!, str),
          ),
          if (on && got != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(child: LinearProgressIndicator(value: got / p.bytes, borderRadius: BorderRadius.circular(4))),
                  TextButton(onPressed: () => device.stopDownload(p), child: Text(str.stop)),
                ],
              ),
            )
          else if (on && !p.installed)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: FilledButton(onPressed: () => device.download(p), child: Text(str.downloadSize(_size(p.bytes)))),
              ),
            ),
        ],
      ),
    );
  }

  static String _size(int bytes) => '${(bytes / 1e6).round()} MB';
}
