import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../strings.dart';
import '../theme.dart';
import 'languages.dart';
import 'words.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(this.device, {super.key});

  final Device device;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: device,
    builder: (context, _) {
      final p = device.prefs!;
      final str = Strings(p.uiLang);
      void open(Widget w) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
      return Scaffold(
        appBar: AppBar(title: Text(str.settings)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 32 + MediaQuery.paddingOf(context).bottom),
          children: [
            Heading(str.speechHeading),
            Panel(
              children: [
                _Row(str.languages, device.languageNames, onTap: () => open(LanguagesScreen(device))),
                _Row(
                  str.yourWords,
                  p.words.isEmpty ? str.yourWordsSub : p.words.join('، '),
                  onTap: () => open(WordsScreen(device)),
                ),
                _Toggle(str.normalizeTitle, str.normalizeSub, p.normalizeKurdish, (v) => device.set('normalizeKurdish', v)),
                _Toggle(str.fillersTitle, str.fillersSub, p.removeFillers, (v) => device.set('removeFillers', v)),
              ],
            ),
            Heading(str.buttonHeading),
            Panel(
              children: [
                _Size(str.size, p.bubbleScale, (v) => device.set('bubbleScale', v)),
                _Toggle(str.livePreviewTitle, str.livePreviewSub, p.livePreview, (v) => device.set('livePreview', v)),
                _Toggle(str.hapticsTitle, null, p.haptics, (v) => device.set('haptics', v)),
              ],
            ),
            Heading(str.appHeading),
            Panel(
              children: [
                _Row(
                  str.uiLangTitle,
                  str.ckb ? 'کوردیی سۆرانی' : 'English',
                  onTap: () => device.set('uiLang', str.ckb ? 'en' : 'ckb'),
                ),
              ],
            ),
            Heading(str.privacyHeading),
            Panel(
              children: [
                _Toggle(str.historyTitle, str.historySub, p.keepHistory, (v) => device.set('keepHistory', v)),
              ],
            ),
            Heading(str.aboutHeading),
            Panel(
              children: [
                _Row(
                  '${str.appName} ${p.version}',
                  str.aboutSub,
                  onTap: () => showLicensePage(context: context, applicationName: str.appName, applicationVersion: p.version),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

const _pad = EdgeInsetsDirectional.fromSTEB(16, 4, 12, 4);

class _Row extends StatelessWidget {
  const _Row(this.title, this.body, {required this.onTap});

  final String title, body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: _pad,
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Text(body, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.title, this.body, this.value, this.onChanged);

  final String title;
  final String? body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: _pad,
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: body == null ? null : Text(body!),
    value: value,
    onChanged: onChanged,
  );
}

class _Size extends StatefulWidget {
  const _Size(this.label, this.value, this.onChanged);

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_Size> createState() => _SizeState();
}

class _SizeState extends State<_Size> {
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final v = _dragged ?? widget.value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: Theme.of(context).textTheme.titleMedium),
          Row(
            children: [
              Expanded(
                child: Slider(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                  min: .7,
                  max: 1.4,
                  divisions: 7,
                  value: v.clamp(.7, 1.4),
                  semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                  onChanged: (v) => setState(() => _dragged = v),
                  onChangeEnd: (v) => widget.onChanged(v),
                ),
              ),
              SizedBox(
                width: 78,
                height: 74,
                child: Center(
                  child: Container(
                    width: 52 * v,
                    height: 52 * v,
                    decoration: BoxDecoration(
                      color: const Color(0xFF17181C),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x33FFFFFF)),
                    ),
                    child: Icon(Icons.mic_none_rounded, color: Colors.white, size: 26 * v),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
