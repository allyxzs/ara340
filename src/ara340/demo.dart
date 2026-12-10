// ARA 340 — Teoria dos Nós.
// A demonstração: apresenta a biblioteca, os invariantes e os polinômios
// de cada nó, tudo calculado de verdade a partir dos códigos PD.

import 'invariantes.dart';
import 'nos.dart';
import 'polinomios.dart';

/// O texto da demonstração (sem quebra de linha final; quem imprime
/// acrescenta a quebra, como `print`).
String textoDemo() {
  final linhas = <String>[];
  linhas.add('ARA 340 — Teoria dos Nós');
  linhas.add('Todo nó tem um invariante.');
  linhas.add('');
  linhas.add('Biblioteca (${biblioteca.length} diagramas):');
  for (final no in biblioteca.values) {
    final inv = Invariantes(no.diagrama);
    final nome = no.nome.padRight(18);
    final notacao = no.notacao.padRight(5);
    linhas.add('  $nome $notacao ${inv.resumo()}');
  }
  linhas.add('');
  linhas.add('Polinômios:');
  for (final nome in ['trevo', 'oito', 'cinquefoil', 'hopf']) {
    final no = biblioteca[nome]!;
    final inv = Invariantes(no.diagrama);
    final rotulo = nome.padRight(11);
    linhas.add(
      '  $rotulo Alexander ${inv.alexander.exibir('t')}; '
      'Jones ${exibirJones(inv.jones)}',
    );
  }
  linhas.add('');
  linhas.add('Identificação pela tupla de invariantes:');
  final trevo = biblioteca['trevo']!.diagrama;
  linhas.add(
    '  o diagrama do trevo é identificado como '
    '"${Invariantes(trevo).identificar()}".',
  );
  linhas.add(
    '  o espelho do trevo é identificado como '
    '"${Invariantes(trevo.espelho()).identificar()}".',
  );
  linhas.add(
    '  o diagrama do oito é identificado como '
    '"${Invariantes(biblioteca['oito']!.diagrama).identificar()}".',
  );
  linhas.add('');
  linhas.add('Gênero (algoritmo de Seifert):');
  for (final nome in ['trevo', 'oito', 'cinquefoil', 'seis_um']) {
    final inv = Invariantes(biblioteca[nome]!.diagrama);
    final rotulo = nome.padRight(11);
    linhas.add(
      '  $rotulo ${inv.circulosSeifert} círculos de Seifert, '
      'gênero ${inv.genero}',
    );
  }
  linhas.add('');
  linhas.add('Servidor web em http://127.0.0.1:3400 (só local).');
  return linhas.join('\n');
}
