// ARA 340 — Teoria dos Nós.
// O conjunto completo de invariantes de um diagrama e a identificação
// entre os nós da biblioteca pela tupla de invariantes.

import 'nos.dart';
import 'polinomios.dart' as pol;

/// Todos os invariantes calculados de um diagrama.
class Invariantes {
  final Diagrama diagrama;

  Invariantes(this.diagrama);

  int get cruzamentos => diagrama.n;

  int get writhe => diagrama.writhe;

  int get componentes => diagrama.nComponentes;

  int get circulosSeifert => diagrama.circulosSeifert();

  int get genero => diagrama.genero();

  /// Só faz sentido para enlaces de 2 componentes.
  int get numeroEnlace => diagrama.numeroEnlace();

  pol.Laurent get alexander => pol.alexander(diagrama);

  /// Jones como mapa em u = q^(1/2) (ver polinomios.dart).
  Map<int, int> get jones => pol.jones(diagrama);

  int get determinante => pol.determinante(diagrama);

  List<int> get codigoDT => diagrama.codigoDT();

  /// A tupla que identifica o nó: cruzamentos, writhe, componentes,
  /// círculos de Seifert, gênero, determinante, Alexander e Jones.
  /// As entradas dos polinômios são ordenadas pelo expoente, para a
  /// comparação ser canônica.
  String get tupla {
    final al = alexander.termos.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final jo = jones.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return [
      cruzamentos,
      writhe,
      componentes,
      circulosSeifert,
      genero,
      determinante,
      al.map((e) => '${e.key}:${e.value}').join(','),
      jo.map((e) => '${e.key}:${e.value}').join(','),
    ].join('|');
  }

  /// Identifica o diagrama entre os nós da biblioteca pela tupla de
  /// invariantes. Devolve o nome interno, ou 'desconhecido'.
  String identificar() {
    for (final no in biblioteca.values) {
      if (Invariantes(no.diagrama).tupla == tupla) return no.nome;
    }
    return 'desconhecido';
  }

  /// Uma linha de resumo dos invariantes, no estilo usado pelo demo e
  /// pela CLI.
  String resumo() {
    final partes = <String>[
      '$cruzamentos cruzamento${cruzamentos == 1 ? '' : 's'}',
      'writhe ${writhe > 0 ? '+' : ''}$writhe',
      '$componentes componente${componentes == 1 ? '' : 's'}',
      '$circulosSeifert círculo${circulosSeifert == 1 ? '' : 's'} de Seifert',
      'gênero $genero',
      'determinante $determinante',
    ];
    if (componentes == 2) {
      partes.add('enlace ${numeroEnlace >= 0 ? '+' : ''}$numeroEnlace');
    }
    return partes.join(', ');
  }
}
