// FILE PATH: lib/widgets/reading_page/more_settings/natural_spacing_control.dart  (NEW file)
//
// Controls for the gaps between words, shown in the style settings right
// after "text alignment":
//   * "Natural word spacing": stops justified text from stretching the gaps
//     (aligns paragraphs to the start of the line);
//   * a slider to make the gaps wider or narrower;
//   * a reset button.
// It writes a small CSS block into the app's own "custom CSS" setting (see
// spacing_css.dart), so nothing you wrote there is touched.
import 'dart:async';

import 'package:anx_reader/config/shared_preference_provider.dart';
import 'package:anx_reader/enums/lang_list.dart';
import 'package:anx_reader/page/reading_page.dart';
import 'package:anx_reader/service/ai/reading_assist.dart'
    show kAssistEnglishLabels;
import 'package:anx_reader/service/spacing_css.dart';
import 'package:anx_reader/utils/toast/common.dart';
import 'package:flutter/material.dart';

const String _kNatural = 'assistNaturalSpacing';
const String _kSpacing = 'assistWordSpacing';

class NaturalSpacingControl extends StatefulWidget {
  const NaturalSpacingControl({super.key});

  @override
  State<NaturalSpacingControl> createState() => _NaturalSpacingControlState();
}

class _NaturalSpacingControlState extends State<NaturalSpacingControl> {
  late bool _natural;
  late double _wordSpacing;

  @override
  void initState() {
    super.initState();
    _natural = Prefs().prefs.getBool(_kNatural) ?? false;
    _wordSpacing = clampWordSpacing(Prefs().prefs.getDouble(_kSpacing) ?? 0);
  }

  bool get _arabic =>
      !kAssistEnglishLabels &&
      (Localizations.localeOf(context).languageCode == 'ar' ||
          Prefs().translateTo == LangListEnum.arabic);

  String _t(String ar, String en) => _arabic ? ar : en;

  /// Saves the choice and applies it to the open book.
  void _apply() {
    unawaited(Prefs().prefs.setBool(_kNatural, _natural));
    unawaited(Prefs().prefs.setDouble(_kSpacing, _wordSpacing));

    final block = buildSpacingBlock(
      natural: _natural,
      wordSpacingEm: _wordSpacing,
    );
    final own = removeSpacingBlock(Prefs().customCSS);
    Prefs().customCSS = mergeSpacingBlock(Prefs().customCSS, block);
    if (block.isNotEmpty && !Prefs().customCSSEnabled) {
      Prefs().customCSSEnabled = true;
      if (own.trim().isNotEmpty) {
        // The reader had switched their own CSS off: tell them it is on again.
        AnxToast.show(
          _t(
            'تم تفعيل «CSS مخصّص» لأن هذا الخيار يعمل من خلاله',
            'Custom CSS was turned on because this option works through it',
          ),
        );
      }
    }
    epubPlayerKey.currentState?.changeStyle(Prefs().bookStyle);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final changed = _natural || _wordSpacing != 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_t('تباعد طبيعي للكلمات', 'Natural word spacing')),
            subtitle: Text(
              _t(
                'يمنع تمدّد المسافات بين الكلمات في الأسطر القصيرة (محاذاة النص لبداية السطر)',
                'Stops the gaps between words from stretching on short lines '
                    '(aligns text to the start of the line)',
              ),
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            value: _natural,
            onChanged: (value) {
              setState(() => _natural = value);
              _apply();
            },
          ),
          Row(
            children: [
              Icon(Icons.space_bar, size: 20, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: Text(_t('تباعد الكلمات', 'Word spacing'))),
              Text(
                '${_wordSpacing.toStringAsFixed(2)} em',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          Slider(
            value: _wordSpacing,
            min: minWordSpacing,
            max: maxWordSpacing,
            divisions: 55,
            onChanged: (value) {
              setState(() => _wordSpacing = clampWordSpacing(value));
              _apply();
            },
          ),
          if (changed)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _natural = false;
                    _wordSpacing = 0;
                  });
                  _apply();
                },
                child: Text(_t('إعادة الضبط', 'Reset')),
              ),
            ),
          const Divider(),
        ],
      ),
    );
  }
}
