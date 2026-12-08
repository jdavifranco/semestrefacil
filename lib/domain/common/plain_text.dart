const _accented = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
const _plain = 'aaaaaeeeeiiiiooooouuuucn';

/// [text] in lower case, without accents and with single spaces, so that
/// "Cálculo  II" and "calculo ii" compare as equal.
String plainText(String text) {
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().trim().split('')) {
    final index = _accented.indexOf(char);
    buffer.write(index < 0 ? char : _plain[index]);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}
