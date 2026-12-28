import 'package:flutter/material.dart';

import '../../core/localization.dart';

/// Looks up a key in the current language from a widget context.
String t(BuildContext context, String key) => L10n.t(key, AppLanguage.of(context));

/// Bengali/English display helpers bound to the active language.
String numberIn(BuildContext context, num value) => localizeNumber(value, AppLanguage.of(context));

String percentIn(BuildContext context, double ratio) => localizePercent(ratio, AppLanguage.of(context));

String dateIn(BuildContext context, DateTime date) => localizeDate(date, AppLanguage.of(context));

String monthIn(BuildContext context, int monthIndex) => monthsFor(AppLanguage.of(context))[monthIndex];

List<String> weekdaysIn(BuildContext context) => weekdaysShortFor(AppLanguage.of(context));

String dayIn(BuildContext context, DateTime date) => localizeNumber(date.day, AppLanguage.of(context));

/// `done • partial • total` style label localized for the active language.
String statusLabelIn(BuildContext context, String status, {bool negative = false}) {
  final code = AppLanguage.of(context);
  if (isEnglish(code)) {
    if (status == 'done') return negative ? 'Avoided' : 'Done';
    return L10n.t('status.$status', code);
  }
  if (status == 'done' && negative) return L10n.t('status.doneAvoid', code);
  return L10n.t('status.$status', code);
}
