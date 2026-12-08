import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter ships no Material, Cupertino or Widgets localizations for
/// Somali (`so`) — REQUIREMENTS risk T-01.
///
/// Phase 02: these delegates load the English system strings for `so`, so
/// dialogs, tooltips and pickers work without errors (Somali is LTR, like
/// English). Phase 04 replaces them with real Somali system strings.
const List<LocalizationsDelegate<Object>> somaliFallbackDelegates = [
  _SomaliMaterialDelegate(),
  _SomaliCupertinoDelegate(),
  _SomaliWidgetsDelegate(),
];

const Locale _systemStringsLocale = Locale('en');

bool _isSomali(Locale locale) => locale.languageCode == 'so';

class _SomaliMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _SomaliMaterialDelegate();

  @override
  bool isSupported(Locale locale) => _isSomali(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(_systemStringsLocale);

  @override
  bool shouldReload(_SomaliMaterialDelegate old) => false;
}

class _SomaliCupertinoDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _SomaliCupertinoDelegate();

  @override
  bool isSupported(Locale locale) => _isSomali(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(_systemStringsLocale);

  @override
  bool shouldReload(_SomaliCupertinoDelegate old) => false;
}

class _SomaliWidgetsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _SomaliWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => _isSomali(locale);

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(_systemStringsLocale);

  @override
  bool shouldReload(_SomaliWidgetsDelegate old) => false;
}
