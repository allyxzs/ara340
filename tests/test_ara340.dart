// ARA 340 — Teoria dos Nós. Testes (sem dependências externas).
// Roda com: dart tests/test_ara340.dart
// Sai com código 1 se algum teste falhar.

import 'dart:io';

import '../src/ara340/demo.dart';
import '../src/ara340/invariantes.dart';
import '../src/ara340/nos.dart';
import '../src/ara340/polinomios.dart';
import '../src/ara340/web.dart';

var _passaram = 0;
var _falharam = 0;
final _falhas = <String>[];

void check(bool condicao, String nome) {
  if (condicao) {
    _passaram++;
  } else {
    _falharam++;
    _falhas.add(nome);
    stderr.writeln('FALHOU: $nome');
  }
}

void igual(Object? obtido, Object? esperado, String nome) {
  check(obtido == esperado, '$nome (esperado $esperado, obtido $obtido)');
}

bool listasIguais(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  // --- biblioteca -------------------------------------------------------
  igual(biblioteca.length, 9, 'biblioteca tem 9 diagramas');
  for (final nome in [
    'desno',
    'trevo',
    'trevo_canhoto',
    'oito',
    'cinquefoil',
    'cinquefoil_canhoto',
    'cinco_dois',
    'seis_um',
    'hopf',
  ]) {
    check(biblioteca.containsKey(nome), 'biblioteca tem $nome');
  }

  // --- desnó ------------------------------------------------------------
  final desno = Invariantes(biblioteca['desno']!.diagrama);
  igual(desno.cruzamentos, 0, 'desno: 0 cruzamentos');
  igual(desno.writhe, 0, 'desno: writhe 0');
  igual(desno.componentes, 1, 'desno: 1 componente');
  igual(desno.circulosSeifert, 1, 'desno: 1 círculo de Seifert');
  igual(desno.genero, 0, 'desno: gênero 0');
  igual(desno.determinante, 1, 'desno: determinante 1');
  igual(desno.alexander.exibir('t'), '1', 'desno: Alexander 1');
  igual(exibirJones(desno.jones), '1', 'desno: Jones 1');
  igual(desno.identificar(), 'desno', 'desno: identifica-se');

  // --- trevo destro -----------------------------------------------------
  final trevo = Invariantes(biblioteca['trevo']!.diagrama);
  igual(trevo.cruzamentos, 3, 'trevo: 3 cruzamentos');
  igual(trevo.writhe, 3, 'trevo: writhe +3');
  igual(trevo.componentes, 1, 'trevo: 1 componente');
  igual(trevo.circulosSeifert, 2, 'trevo: 2 círculos de Seifert');
  igual(trevo.genero, 1, 'trevo: gênero 1');
  igual(trevo.determinante, 3, 'trevo: determinante 3');
  igual(
    trevo.alexander.exibir('t'),
    't - 1 + t⁻¹',
    'trevo: Alexander t - 1 + t⁻¹',
  );
  igual(
    exibirJones(trevo.jones),
    'q⁻¹ + q⁻³ - q⁻⁴',
    'trevo: Jones q⁻¹ + q⁻³ - q⁻⁴',
  );
  igual(trevo.identificar(), 'trevo', 'trevo: identifica-se');
  check(
    listasIguais(trevo.codigoDT.map((e) => e.abs()).toList(), [4, 6, 2]),
    'trevo: DT |4 6 2|',
  );

  // --- trevo canhoto (espelho) ------------------------------------------
  final canhoto = Invariantes(biblioteca['trevo_canhoto']!.diagrama);
  igual(canhoto.writhe, -3, 'trevo canhoto: writhe -3');
  igual(canhoto.determinante, 3, 'trevo canhoto: determinante 3');
  igual(canhoto.genero, 1, 'trevo canhoto: gênero 1');
  igual(
    canhoto.alexander.exibir('t'),
    't - 1 + t⁻¹',
    'trevo canhoto: Alexander igual ao do destro',
  );
  igual(
    exibirJones(canhoto.jones),
    '-q⁴ + q³ + q',
    'trevo canhoto: Jones -q⁴ + q³ + q',
  );
  igual(canhoto.identificar(), 'trevo_canhoto', 'trevo canhoto: identifica-se');
  // O espelho do trevo destro é o trevo canhoto.
  igual(
    Invariantes(biblioteca['trevo']!.diagrama.espelho()).identificar(),
    'trevo_canhoto',
    'espelho do trevo identifica-se como canhoto',
  );
  igual(
    exibirJones(
      Invariantes(biblioteca['trevo']!.diagrama.espelho()).jones,
    ),
    '-q⁴ + q³ + q',
    'Jones do espelho do trevo é o do canhoto',
  );

  // --- oito (anfiquiral) ------------------------------------------------
  final oito = Invariantes(biblioteca['oito']!.diagrama);
  igual(oito.cruzamentos, 4, 'oito: 4 cruzamentos');
  igual(oito.writhe, 0, 'oito: writhe 0');
  igual(oito.circulosSeifert, 3, 'oito: 3 círculos de Seifert');
  igual(oito.genero, 1, 'oito: gênero 1');
  igual(oito.determinante, 5, 'oito: determinante 5');
  igual(
    oito.alexander.exibir('t'),
    '-t + 3 - t⁻¹',
    'oito: Alexander -t + 3 - t⁻¹',
  );
  igual(
    exibirJones(oito.jones),
    'q² - q + 1 - q⁻¹ + q⁻²',
    'oito: Jones q² - q + 1 - q⁻¹ + q⁻²',
  );
  igual(oito.identificar(), 'oito', 'oito: identifica-se');
  check(
    listasIguais(oito.codigoDT.map((e) => e.abs()).toList(), [4, 6, 8, 2]),
    'oito: DT |4 6 8 2|',
  );
  // Anfiquiral: o espelho do oito é o próprio oito.
  igual(
    Invariantes(biblioteca['oito']!.diagrama.espelho()).identificar(),
    'oito',
    'oito: espelho identifica-se como oito (anfiquiral)',
  );

  // --- cinquefoil destro -------------------------------------------------
  final cinq = Invariantes(biblioteca['cinquefoil']!.diagrama);
  igual(cinq.cruzamentos, 5, 'cinquefoil: 5 cruzamentos');
  igual(cinq.writhe, 5, 'cinquefoil: writhe +5');
  igual(cinq.circulosSeifert, 2, 'cinquefoil: 2 círculos de Seifert');
  igual(cinq.genero, 2, 'cinquefoil: gênero 2');
  igual(cinq.determinante, 5, 'cinquefoil: determinante 5');
  igual(
    cinq.alexander.exibir('t'),
    't² - t + 1 - t⁻¹ + t⁻²',
    'cinquefoil: Alexander t² - t + 1 - t⁻¹ + t⁻²',
  );
  igual(
    exibirJones(cinq.jones),
    'q⁻² + q⁻⁴ - q⁻⁵ + q⁻⁶ - q⁻⁷',
    'cinquefoil: Jones q⁻² + q⁻⁴ - q⁻⁵ + q⁻⁶ - q⁻⁷',
  );
  igual(cinq.identificar(), 'cinquefoil', 'cinquefoil: identifica-se');
  check(
    listasIguais(cinq.codigoDT.map((e) => e.abs()).toList(), [6, 8, 10, 2, 4]),
    'cinquefoil: DT |6 8 10 2 4|',
  );

  // --- cinquefoil canhoto ------------------------------------------------
  final cinqC = Invariantes(biblioteca['cinquefoil_canhoto']!.diagrama);
  igual(cinqC.writhe, -5, 'cinquefoil canhoto: writhe -5');
  igual(cinqC.genero, 2, 'cinquefoil canhoto: gênero 2');
  igual(
    exibirJones(cinqC.jones),
    '-q⁷ + q⁶ - q⁵ + q⁴ + q²',
    'cinquefoil canhoto: Jones -q⁷ + q⁶ - q⁵ + q⁴ + q²',
  );
  igual(
    cinqC.identificar(),
    'cinquefoil_canhoto',
    'cinquefoil canhoto: identifica-se',
  );

  // --- 5_2 ---------------------------------------------------------------
  final cincoDois = Invariantes(biblioteca['cinco_dois']!.diagrama);
  igual(cincoDois.cruzamentos, 5, '5_2: 5 cruzamentos');
  igual(cincoDois.writhe, -5, '5_2: writhe -5');
  igual(cincoDois.circulosSeifert, 4, '5_2: 4 círculos de Seifert');
  igual(cincoDois.genero, 1, '5_2: gênero 1');
  igual(cincoDois.determinante, 7, '5_2: determinante 7');
  igual(
    cincoDois.alexander.exibir('t'),
    '2t - 3 + 2t⁻¹',
    '5_2: Alexander 2t - 3 + 2t⁻¹',
  );
  igual(
    exibirJones(cincoDois.jones),
    '-q⁶ + q⁵ - q⁴ + 2q³ - q² + q',
    '5_2: Jones -q⁶ + q⁵ - q⁴ + 2q³ - q² + q',
  );
  igual(cincoDois.identificar(), 'cinco_dois', '5_2: identifica-se');
  check(
    listasIguais(
      cincoDois.codigoDT.map((e) => e.abs()).toList(),
      [4, 8, 10, 2, 6],
    ),
    '5_2: DT |4 8 10 2 6|',
  );

  // --- 6_1 ---------------------------------------------------------------
  final seisUm = Invariantes(biblioteca['seis_um']!.diagrama);
  igual(seisUm.cruzamentos, 6, '6_1: 6 cruzamentos');
  igual(seisUm.writhe, -2, '6_1: writhe -2');
  igual(seisUm.circulosSeifert, 5, '6_1: 5 círculos de Seifert');
  igual(seisUm.genero, 1, '6_1: gênero 1');
  igual(seisUm.determinante, 9, '6_1: determinante 9');
  igual(
    seisUm.alexander.exibir('t'),
    '-2t + 5 - 2t⁻¹',
    '6_1: Alexander -2t + 5 - 2t⁻¹',
  );
  igual(
    exibirJones(seisUm.jones),
    'q⁴ - q³ + q² - 2q + 2 - q⁻¹ + q⁻²',
    '6_1: Jones q⁴ - q³ + q² - 2q + 2 - q⁻¹ + q⁻²',
  );
  igual(seisUm.identificar(), 'seis_um', '6_1: identifica-se');
  check(
    listasIguais(
      seisUm.codigoDT.map((e) => e.abs()).toList(),
      [4, 8, 12, 10, 2, 6],
    ),
    '6_1: DT |4 8 12 10 2 6|',
  );

  // --- enlace de Hopf ----------------------------------------------------
  final hopf = Invariantes(biblioteca['hopf']!.diagrama);
  igual(hopf.cruzamentos, 2, 'hopf: 2 cruzamentos');
  igual(hopf.writhe, -2, 'hopf: writhe -2');
  igual(hopf.componentes, 2, 'hopf: 2 componentes');
  igual(hopf.numeroEnlace, -1, 'hopf: número de enlace -1');
  igual(hopf.circulosSeifert, 2, 'hopf: 2 círculos de Seifert');
  igual(hopf.genero, 0, 'hopf: gênero 0');
  igual(hopf.determinante, 2, 'hopf: determinante 2');
  igual(
    hopf.alexander.exibir('t'),
    't - 1',
    'hopf: Alexander t - 1',
  );
  igual(
    exibirJones(hopf.jones),
    '-q^(5/2) - q^(1/2)',
    'hopf: Jones -q^(5/2) - q^(1/2)',
  );
  igual(hopf.identificar(), 'hopf', 'hopf: identifica-se');

  // --- códigos DT canônicos da biblioteca --------------------------------
  for (final no in biblioteca.values) {
    check(
      listasIguais(
        no.diagrama.codigoDT().map((e) => e.abs()).toList(),
        no.dt.map((e) => e.abs()).toList(),
      ),
      'DT de ${no.nome}: |${no.diagrama.codigoDT()}| = |${no.dt}|',
    );
  }

  // --- polinômios de Laurent ---------------------------------------------
  final p = Laurent({2: 1, 0: -1, -2: 1});
  igual(p.avaliarEm1(), 1, 'Laurent: avalia em 1');
  igual(p.avaliarEmMenos1(), 1, 'Laurent: avalia em -1');
  igual(
    (p * Laurent({1: 1, -1: 1})).exibir('t'),
    't³ + t⁻³',
    'Laurent: multiplica',
  );
  igual(
    Laurent.determinante([
      [Laurent.constante(2), Laurent.monomio(1, 1)],
      [Laurent.constante(1), Laurent.constante(3)],
    ]).exibir('t'),
    '-t + 6',
    'Laurent: determinante 2x2',
  );

  // --- demo ---------------------------------------------------------------
  final demo = textoDemo();
  check(demo.contains('ARA 340 — Teoria dos Nós'), 'demo: título');
  check(demo.contains('q⁻¹ + q⁻³ - q⁻⁴'), 'demo: Jones do trevo');
  check(demo.contains('q² - q + 1 - q⁻¹ + q⁻²'), 'demo: Jones do oito');
  check(demo.contains('t² - t + 1 - t⁻¹ + t⁻²'), 'demo: Alexander do cinquefoil');
  check(demo.contains('enlace -1'), 'demo: enlace do Hopf');
  check(demo.contains('"trevo"'), 'demo: identificação do trevo');
  check(demo.contains('127.0.0.1:3400'), 'demo: endereço do servidor');
  igual(demo.split('\n').length, 32, 'demo: 32 linhas');

  // --- SVG ----------------------------------------------------------------
  final svg = graficoSvg();
  check(svg.startsWith('<svg '), 'svg: começa com <svg');
  check(svg.endsWith('\n'), 'svg: termina com quebra de linha');
  final nM = 'M'.allMatches(svg).length;
  igual(nM, 3, 'svg: 3 trechos (3 falhas nos cruzamentos)');
  check(svg.contains('Trevo destro (3_1)'), 'svg: título');
  check(svg.contains('q⁻¹ + q⁻³ - q⁻⁴'), 'svg: Jones');
  check(svg.contains('stroke="#1e3a5f"'), 'svg: cor da curva');

  // --- resumo ---------------------------------------------------------------
  stdout.writeln('$_passaram testes passaram, $_falharam falharam.');
  if (_falharam > 0) {
    stderr.writeln('Falhas: ${_falhas.join('; ')}');
    exit(1);
  }
}
