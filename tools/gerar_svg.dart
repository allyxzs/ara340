// ARA 340 — Teoria dos Nós.
// Gera assets/grafico.svg a partir do gerador em src/ara340/web.dart.
// Uso: dart tools/gerar_svg.dart

import 'dart:io';

import '../src/ara340/web.dart';

void main() {
  final svg = graficoSvg();
  final arquivo = File('assets/grafico.svg');
  arquivo.writeAsStringSync(svg);
  stdout.writeln('assets/grafico.svg gerado (${svg.length} bytes).');
}
