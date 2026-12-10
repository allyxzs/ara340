// ARA 340 — Teoria dos Nós.
// JSON montado à mão (sem dependências externas), com escape correto de
// strings.

/// Escapa uma string para uso dentro de aspas duplas em JSON.
String escaparJson(String s) {
  final buf = StringBuffer();
  for (final c in s.runes) {
    switch (c) {
      case 0x22:
        buf.write(r'\"');
      case 0x5C:
        buf.write(r'\\');
      case 0x0A:
        buf.write(r'\n');
      case 0x0D:
        buf.write(r'\r');
      case 0x09:
        buf.write(r'\t');
      default:
        if (c < 0x20) {
          buf.write('\\u${c.toRadixString(16).padLeft(4, '0')}');
        } else {
          buf.write(String.fromCharCode(c));
        }
    }
  }
  return buf.toString();
}

/// Um objeto JSON a partir de pares (chave, valor já serializado).
String objetoJson(Map<String, String> campos) {
  final partes = campos.entries
      .map((e) => '"${escaparJson(e.key)}": ${e.value}')
      .join(', ');
  return '{$partes}';
}

/// Um valor JSON a partir de um valor Dart simples.
String valorJson(Object? v) {
  if (v == null) return 'null';
  if (v is bool) return v ? 'true' : 'false';
  if (v is num) return v.toString();
  if (v is String) return '"${escaparJson(v)}"';
  if (v is List) return '[${v.map(valorJson).join(', ')}]';
  if (v is Map) {
    return objetoJson(
      v.map((k, val) => MapEntry(k.toString(), valorJson(val))),
    );
  }
  throw ArgumentError('valor não serializável: $v');
}
