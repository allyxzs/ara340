// ARA 340 — Teoria dos Nós.
// Polinômios de Laurent (expoente -> coeficiente inteiro), o polinômio de
// Alexander (via matriz de Alexander/Fox) e o polinômio de Jones (via soma
// de estados do bracket de Kauffman).
//
// Convenções (documentadas no README):
// * Alexander: matriz de Alexander obtida por derivadas de Fox da
//   apresentação de Wirtinger; o menor (n-1)x(n-1) tem determinante igual
//   ao polinômio de Alexander a menos de unidade, e normalizamos para a
//   forma simétrica com Δ(1) = 1 — o mesmo polinômio que det(V - t·Vᵀ)
//   da matriz de Seifert.
// * Jones: bracket ⟨D⟩ = Σ A^(#A-#B) · (-A²-A⁻²)^(laços-1), com
//   A-smoothing unindo (i—l) e (k—j) na convenção do Knot Atlas;
//   f = (-A)^(3·writhe) · ⟨D⟩; A = q^(-1/4). O resultado é devolvido como
//   mapa expoente->coeficiente na variável u = q^(1/2) (expoentes pares
//   para nós, ímpares para o enlace de Hopf).

import 'nos.dart';

/// Polinômio de Laurent com coeficientes inteiros.
class Laurent {
  /// expoente -> coeficiente (sem zeros).
  final Map<int, int> termos;

  Laurent([Map<int, int>? termos])
      : termos = Map<int, int>.fromEntries(
          (termos ?? {}).entries.where((e) => e.value != 0),
        );

  factory Laurent.constante(int c) => c == 0 ? Laurent() : Laurent({0: c});

  factory Laurent.monomio(int expoente, int coeficiente) =>
      coeficiente == 0 ? Laurent() : Laurent({expoente: coeficiente});

  bool get isZero => termos.isEmpty;

  Laurent operator +(Laurent outro) {
    final r = Map<int, int>.from(termos);
    for (final e in outro.termos.entries) {
      r[e.key] = (r[e.key] ?? 0) + e.value;
      if (r[e.key] == 0) r.remove(e.key);
    }
    return Laurent(r);
  }

  Laurent operator -(Laurent outro) => this + (-outro);

  Laurent operator -() =>
      Laurent(termos.map((k, v) => MapEntry(k, -v)));

  Laurent operator *(Laurent outro) {
    final r = <int, int>{};
    for (final a in termos.entries) {
      for (final b in outro.termos.entries) {
        r[a.key + b.key] = (r[a.key + b.key] ?? 0) + a.value * b.value;
      }
    }
    r.removeWhere((_, v) => v == 0);
    return Laurent(r);
  }

  /// Desloca todos os expoentes por [d] (multiplica por t^d).
  Laurent deslocar(int d) =>
      Laurent(termos.map((k, v) => MapEntry(k + d, v)));

  /// Valor em t = 1.
  int avaliarEm1() => termos.values.fold(0, (a, b) => a + b);

  /// Valor em t = -1.
  int avaliarEmMenos1() => termos.entries
      .fold(0, (s, e) => s + e.value * (e.key.isEven ? 1 : -1));

  int get menorExpoente =>
      termos.isEmpty ? 0 : termos.keys.reduce((a, b) => a < b ? a : b);

  int get maiorExpoente =>
      termos.isEmpty ? 0 : termos.keys.reduce((a, b) => a > b ? a : b);

  /// Normaliza para a forma simétrica com Δ(1) = 1 (para nós).
  Laurent normalizarNo() {
    if (isZero) return this;
    final lo = menorExpoente;
    final hi = maiorExpoente;
    final soma = lo + hi;
    var p = this;
    if (soma.isEven) {
      p = deslocar(-soma ~/ 2);
    }
    if (p.avaliarEm1() == -1) p = -p;
    return p;
  }

  /// Normaliza para enlaces: menor expoente 0 e coeficiente líder positivo.
  Laurent normalizarEnlace() {
    if (isZero) return this;
    var p = deslocar(-menorExpoente);
    if (p.termos[p.maiorExpoente]! < 0) p = -p;
    return p;
  }

  /// Determinante de uma matriz quadrada de Laurent por expansão (n pequeno).
  static Laurent determinante(List<List<Laurent>> m) {
    final n = m.length;
    if (n == 0) return Laurent.constante(1);
    if (n == 1) return m[0][0];
    var total = Laurent();
    for (var j = 0; j < n; j++) {
      if (m[0][j].isZero) continue;
      final menor = <List<Laurent>>[];
      for (var i = 1; i < n; i++) {
        final linha = <Laurent>[];
        for (var jj = 0; jj < n; jj++) {
          if (jj != j) linha.add(m[i][jj]);
        }
        menor.add(linha);
      }
      final termo = m[0][j] * determinante(menor);
      total = j.isEven ? total + termo : total - termo;
    }
    return total;
  }

  /// Formata como "t² - t + 1 - t⁻¹ + t⁻²" (expoentes em sobrescrito).
  String exibir(String variavel) {
    if (isZero) return '0';
    final exps = termos.keys.toList()..sort((a, b) => b.compareTo(a));
    final partes = <String>[];
    for (var i = 0; i < exps.length; i++) {
      final e = exps[i];
      final c = termos[e]!;
      final sinal = c < 0 ? '-' : '+';
      final abs = c.abs();
      String termo;
      if (e == 0) {
        termo = '$abs';
      } else if (e == 1) {
        termo = abs == 1 ? variavel : '$abs$variavel';
      } else if (e == -1) {
        termo = abs == 1 ? '$variavel⁻¹' : '$abs$variavel⁻¹';
      } else {
        termo = abs == 1
            ? '$variavel${_sobrescrito(e)}'
            : '$abs$variavel${_sobrescrito(e)}';
      }
      if (i == 0) {
        partes.add('${sinal == '-' ? '-' : ''}$termo');
      } else {
        partes.add(' $sinal $termo');
      }
    }
    return partes.join();
  }

  static String _sobrescrito(int e) {
    const mapa = {
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
      '-': '⁻',
    };
    return e.toString().split('').map((c) => mapa[c]!).join();
  }

  @override
  bool operator ==(Object outro) =>
      outro is Laurent &&
      termos.length == outro.termos.length &&
      termos.entries.every((e) => outro.termos[e.key] == e.value);

  @override
  int get hashCode =>
      termos.entries.fold(0, (h, e) => h ^ e.key.hashCode ^ e.value.hashCode);

  @override
  String toString() => exibir('t');
}

/// Arcos de Wirtinger de um diagrama: as hebras superiores máximas.
/// Duas arestas pertencem ao mesmo arco quando estão ligadas por um
/// cruzamento como hebra superior (união das duas arestas superiores).
Map<int, int> arcosDe(Diagrama d) {
  final pai = <int, int>{for (final e in d.arestas) e: e};

  int raiz(int x) {
    while (pai[x] != x) {
      pai[x] = pai[pai[x]]!;
      x = pai[x]!;
    }
    return x;
  }

  void unir(int a, int b) {
    final ra = raiz(a);
    final rb = raiz(b);
    if (ra != rb) pai[ra] = rb;
  }

  for (var i = 0; i < d.n; i++) {
    unir(d.entraSuperior[i], d.saiSuperior[i]);
  }
  final ids = <int, int>{};
  final arcoDe = <int, int>{};
  for (final e in d.arestas) {
    final r = raiz(e);
    ids.putIfAbsent(r, () => ids.length);
    arcoDe[e] = ids[r]!;
  }
  return arcoDe;
}

/// Polinômio de Alexander de um diagrama.
///
/// Método: matriz de Alexander da apresentação de Wirtinger, por derivadas
/// de Fox. Para um cruzamento positivo, com a = arco inferior entrante,
/// b = arco superior e c = arco inferior saliente, a linha é
/// a: t, b: 1-t, c: -1; para um cruzamento negativo, a: t⁻¹, b: 1-t⁻¹,
/// c: -1. Apaga-se uma linha e uma coluna e toma-se o determinante do
/// menor (n-1)x(n-1); o resultado é o polinômio de Alexander a menos de
/// unidade, normalizado para a forma simétrica com Δ(1) = 1 (nós) ou com
/// menor expoente 0 e coeficiente líder positivo (enlaces).
Laurent alexander(Diagrama d) {
  if (d.n == 0) return Laurent.constante(1);
  final arcoDe = arcosDe(d);
  final nArcos = arcoDe.values.toSet().length;
  final linhas = <List<Laurent>>[];
  for (var idx = 0; idx < d.n; idx++) {
    final c = d.pd[idx];
    final a = arcoDe[c[0]]!;
    final b = arcoDe[c[1]]!;
    final cc = arcoDe[c[2]]!;
    final linha = List<Laurent>.generate(nArcos, (_) => Laurent());
    if (d.sinais[idx] == 1) {
      linha[a] = linha[a] + Laurent.monomio(1, 1);
      linha[b] = linha[b] + Laurent.constante(1) - Laurent.monomio(1, 1);
      linha[cc] = linha[cc] + Laurent.constante(-1);
    } else {
      linha[a] = linha[a] + Laurent.monomio(-1, 1);
      linha[b] = linha[b] + Laurent.constante(1) - Laurent.monomio(-1, 1);
      linha[cc] = linha[cc] + Laurent.constante(-1);
    }
    linhas.add(linha);
  }
  final menor = <List<Laurent>>[];
  for (var i = 0; i < linhas.length - 1; i++) {
    menor.add(linhas[i].sublist(0, linhas[i].length - 1));
  }
  final det = Laurent.determinante(menor);
  if (d.nComponentes == 1) return det.normalizarNo();
  return det.normalizarEnlace();
}

/// Determinante do nó/enlace: |Δ(-1)|.
int determinante(Diagrama d) {
  if (d.n == 0) return 1;
  return alexander(d).avaliarEmMenos1().abs();
}

/// Soma de estados do bracket de Kauffman ⟨D⟩, como mapa expoente->coef
/// na variável A. A-smoothing une (i—l) e (k—j); B-smoothing une (i—j)
/// e (k—l) (convenção do Knot Atlas).
Map<int, int> bracket(Diagrama d) {
  if (d.n == 0) return {0: 1};
  final total = <int, int>{};
  for (var mascara = 0; mascara < (1 << d.n); mascara++) {
    final pai = <int, int>{for (final e in d.arestas) e: e};

    int raiz(int x) {
      while (pai[x] != x) {
        pai[x] = pai[pai[x]]!;
        x = pai[x]!;
      }
      return x;
    }

    void unir(int a, int b) {
      final ra = raiz(a);
      final rb = raiz(b);
      if (ra != rb) pai[ra] = rb;
    }

    var nA = 0;
    for (var idx = 0; idx < d.n; idx++) {
      final c = d.pd[idx];
      final ehA = (mascara >> idx) & 1 == 1;
      if (ehA) {
        nA++;
        unir(c[0], c[3]);
        unir(c[2], c[1]);
      } else {
        unir(c[0], c[1]);
        unir(c[2], c[3]);
      }
    }
    final lacos = d.arestas.map(raiz).toSet().length;
    final nB = d.n - nA;
    // termo: A^(nA-nB) * d^(laços-1), d = -A² - A⁻²
    var termo = Laurent.monomio(nA - nB, 1);
    final dpol = Laurent({2: -1, -2: -1});
    for (var k = 0; k < lacos - 1; k++) {
      termo = termo * dpol;
    }
    for (final e in termo.termos.entries) {
      total[e.key] = (total[e.key] ?? 0) + e.value;
    }
  }
  total.removeWhere((_, v) => v == 0);
  return total;
}

/// Polinômio de Jones como mapa expoente->coeficiente na variável
/// u = q^(1/2). Para nós, todos os expoentes são pares (polinômio em q);
/// para o enlace de Hopf, são ímpares (q^(1/2) e q^(5/2)).
Map<int, int> jones(Diagrama d) {
  if (d.n == 0) return {0: 1};
  final br = bracket(d);
  final w = d.writhe;
  // f = (-A)^(3w) * <D>; (-A)^(3w) = (-1)^w * A^(3w).
  final coef = w.isOdd ? -1 : 1;
  final f = Laurent(br).deslocar(3 * w) * Laurent.constante(coef);
  final saida = <int, int>{};
  for (final e in f.termos.entries) {
    // A^m -> u^(-m/2); exige m par (sempre vale aqui).
    assert(e.key.isEven, 'expoente ímpar no bracket normalizado: ${e.key}');
    final k = -e.key ~/ 2;
    saida[k] = (saida[k] ?? 0) + e.value;
  }
  saida.removeWhere((_, v) => v == 0);
  return saida;
}

/// Formata um polinômio de Jones (mapa em u = q^(1/2)) como texto.
String exibirJones(Map<int, int> j) {
  if (j.isEmpty) return '0';
  final exps = j.keys.toList()..sort((a, b) => b.compareTo(a));
  final partes = <String>[];
  for (var i = 0; i < exps.length; i++) {
    final k = exps[i];
    final c = j[k]!;
    final sinal = c < 0 ? '-' : '+';
    final abs = c.abs();
    String termo;
    if (k.isEven) {
      final e = k ~/ 2;
      if (e == 0) {
        termo = '$abs';
      } else if (e == 1) {
        termo = abs == 1 ? 'q' : '${abs}q';
      } else if (e == -1) {
        termo = abs == 1 ? 'q⁻¹' : '${abs}q⁻¹';
      } else {
        termo = abs == 1
            ? 'q${Laurent._sobrescrito(e)}'
            : '$abs' 'q${Laurent._sobrescrito(e)}';
      }
    } else {
      // expoente semi-inteiro: q^(k/2)
      final num = k.abs();
      termo = abs == 1 ? 'q^($num/2)' : '${abs}q^($num/2)';
      if (k < 0) termo = abs == 1 ? 'q^(-$num/2)' : '${abs}q^(-$num/2)';
    }
    if (i == 0) {
      partes.add('${sinal == '-' ? '-' : ''}$termo');
    } else {
      partes.add(' $sinal $termo');
    }
  }
  return partes.join();
}
