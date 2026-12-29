class WaveText {
  const WaveText._();

  static final RegExp _emDashForms = RegExp(
    r'&(?:mdash|#8212|#x2014);|[―⸺⸻]',
    caseSensitive: false,
  );
  static final RegExp _enDashForms = RegExp(
    r'&(?:ndash|#8211|#x2013);',
    caseSensitive: false,
  );
  static final RegExp _doubleHyphen = RegExp(
    r'(?<=\s)--+(?=\s)|(?<=[A-Za-z])--+(?=[A-Za-z])',
  );
  static final RegExp _numberRange = RegExp(r'(?<=\d)[^\S\n]*—[^\S\n]*(?=\d)');
  static final RegExp _leadingDash = RegExp(
    r'^[^\S\n]*[—–][^\S\n]*',
    multiLine: true,
  );
  static final RegExp _emDash = RegExp(r'[^\S\n]*—[^\S\n]*');
  static final RegExp _spacedEnDash = RegExp(r'[^\S\n]+–[^\S\n]+');
  static final RegExp _commaBeforeMark = RegExp(r',[^\S\n]*(?=[.,!?;:])');
  static final RegExp _trailingComma = RegExp(r',[^\S\n]*$', multiLine: true);

  static String withoutDashes(String text) => text
      .replaceAll(_emDashForms, '—')
      .replaceAll(_enDashForms, '–')
      .replaceAll(_doubleHyphen, '—')
      .replaceAll(_numberRange, '-')
      .replaceAll(_leadingDash, '- ')
      .replaceAll(_emDash, ', ')
      .replaceAll(_spacedEnDash, ', ')
      .replaceAll(_commaBeforeMark, '')
      .replaceAll(_trailingComma, '');
}
