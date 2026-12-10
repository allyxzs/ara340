// ARA 340 — Teoria dos Nós.
// Diagramas de nós e enlaces por código PD (planar diagram, convenção do
// Knot Atlas) e código DT, com os invariantes combinatórios básicos.
//
// Convenção PD (Knot Atlas): um cruzamento é X[i,j,k,l], onde i é a aresta
// inferior entrante e j, k, l seguem no sentido anti-horário; a hebra
// inferior vai de i a k e a hebra superior liga j a l. As arestas são
// numeradas ao longo do percurso de cada componente. O sinal de um
// cruzamento é +1 quando a hebra superior vai de l para j, e -1 quando
// vai de j para l.

/// Um diagrama de nó ou enlace, dado pelo seu código PD.
class Diagrama {
  /// Cada cruzamento é [i, j, k, l].
  final List<List<int>> pd;

  late final int n = pd.length;

  /// Arestas 1..2n (vazio para o desnó).
  late final List<int> arestas =
      n == 0 ? <int>[] : List<int>.generate(2 * n, (i) => i + 1);

  /// Componentes (listas de arestas, em ordem de percurso).
  late final List<List<int>> componentes = _componentes();

  /// Componente de cada aresta.
  late final Map<int, int> compDe = {
    for (var c = 0; c < componentes.length; c++)
      for (final e in componentes[c]) e: c,
  };

  /// Sucessor de cada aresta no percurso da sua componente.
  late final Map<int, int> prox = {
    for (final comp in componentes)
      for (var t = 0; t < comp.length; t++) comp[t]: comp[(t + 1) % comp.length],
  };

  /// Sinal de cada cruzamento (+1 ou -1).
  late final List<int> sinais = _sinais();

  /// Hebras superiores de cada cruzamento: [entrantes, salientes].
  /// Calculadas uma só vez e partilhadas pelos dois acessores.
  late final List<List<int>> _hebrasCalculadas = _calcularHebras();

  /// Aresta superior entrante de cada cruzamento.
  late final List<int> entraSuperior = _hebrasCalculadas[0];

  /// Aresta superior saliente de cada cruzamento.
  late final List<int> saiSuperior = _hebrasCalculadas[1];

  Diagrama(List<List<int>> pd) : pd = pd.map((c) => List<int>.from(c)).toList();

  List<List<int>> _componentes() {
    final pai = <int, int>{for (final e in arestas) e: e};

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

    for (final c in pd) {
      unir(c[0], c[2]);
      unir(c[1], c[3]);
    }
    final grupos = <int, List<int>>{};
    for (final e in arestas) {
      grupos.putIfAbsent(raiz(e), () => []).add(e);
    }
    return grupos.values.toList();
  }

  /// Determina a hebra superior de cada cruzamento e o seu sinal.
  ///
  /// Para cada aresta superior e, olha-se a OUTRA aparição de e no PD:
  /// se e é i noutro cruzamento, e termina lá e começa aqui (é a aresta
  /// superior saliente); se é k, começa lá e termina aqui (é a entrante);
  /// se é superior nos dois cruzamentos, decide-se por prox().
  List<List<int>> _calcularHebras() {
    final pos = <int, List<(int, String)>>{};
    for (var idx = 0; idx < n; idx++) {
      final c = pd[idx];
      const nomes = ['i', 'j', 'k', 'l'];
      for (var p = 0; p < 4; p++) {
        pos.putIfAbsent(c[p], () => []).add((idx, nomes[p]));
      }
    }
    final entra = <int>[];
    final sai = <int>[];
    for (var idx = 0; idx < n; idx++) {
      final c = pd[idx];
      final i = c[0], j = c[1], k = c[2], l = c[3];
      assert(prox[i] == k, 'PD inconsistente: prox($i) != $k em $c');
      final papel = <int, String>{};
      for (final e in [j, l]) {
        final outra = pos[e]!.firstWhere((o) => o.$1 != idx);
        final dpos = outra.$2;
        if (dpos == 'i') {
          papel[e] = 'sai';
        } else if (dpos == 'k') {
          papel[e] = 'entra';
        } else {
          final outraSuperiorAqui = e == j ? l : j;
          final dc = pd[outra.$1];
          final outraSuperiorLa = e == dc[1] ? dc[3] : dc[1];
          if (prox[e] == outraSuperiorAqui) {
            papel[e] = 'entra';
          } else if (prox[e] == outraSuperiorLa) {
            papel[e] = 'sai';
          } else {
            throw StateError('hebra superior ambígua em $c');
          }
        }
      }
      final entraE = papel[j] == 'entra' ? j : l;
      final saiE = papel[j] == 'entra' ? l : j;
      assert(papel[entraE] == 'entra' && papel[saiE] == 'sai');
      entra.add(entraE);
      sai.add(saiE);
    }
    return [entra, sai];
  }

  List<int> _sinais() {
    // O sinal é +1 quando a hebra superior vai de l para j.
    return List<int>.generate(
      n,
      (idx) => entraSuperior[idx] == pd[idx][3] ? 1 : -1,
    );
  }

  /// Writhe: soma dos sinais dos cruzamentos.
  int get writhe => sinais.fold(0, (a, b) => a + b);

  /// Número de componentes (1 para nós; 2 para o enlace de Hopf).
  int get nComponentes => n == 0 ? 1 : componentes.length;

  /// Círculos de Seifert, pelo algoritmo de Seifert (suavização orientada).
  int circulosSeifert() {
    if (n == 0) return 1;
    final proxS = Map<int, int>.from(prox);
    for (var idx = 0; idx < n; idx++) {
      final c = pd[idx];
      proxS[c[0]] = saiSuperior[idx];
      proxS[entraSuperior[idx]] = c[2];
    }
    final vistos = <int>{};
    var circulos = 0;
    for (final e in arestas) {
      if (vistos.contains(e)) continue;
      circulos++;
      var x = e;
      while (!vistos.contains(x)) {
        vistos.add(x);
        x = proxS[x]!;
      }
    }
    return circulos;
  }

  /// Gênero da superfície de Seifert: g = (2 - μ - s + c) / 2.
  int genero() {
    final mu = nComponentes;
    final s = circulosSeifert();
    final num = 2 - mu - s + n;
    assert(num.isEven && num >= 0, 'gênero inválido: $num');
    return num ~/ 2;
  }

  /// Número de enlace (para enlaces de 2 componentes): metade da soma dos
  /// sinais dos cruzamentos entre componentes distintas.
  int numeroEnlace() {
    var soma = 0;
    for (var idx = 0; idx < n; idx++) {
      final c = pd[idx];
      if (compDe[c[0]] != compDe[c[1]]) soma += sinais[idx];
    }
    assert(soma.isEven, 'soma de enlace ímpar: $soma');
    return soma ~/ 2;
  }

  /// Espelho do diagrama: X[i,j,k,l] -> X[i,l,k,j] (troca todos os sinais).
  Diagrama espelho() =>
      Diagrama(pd.map((c) => [c[0], c[3], c[2], c[1]]).toList());

  /// Código DT, caminhando a partir da aresta 1.
  /// Regra do Knot Atlas: o rótulo par leva sinal negativo quando o
  /// percurso passa POR BAIXO do cruzamento. O código depende do ponto de
  /// partida (uma rotação cíclica); a biblioteca guarda o representante
  /// do Knot Atlas e o teste compara os valores absolutos.
  List<int> codigoDT() {
    if (n == 0) return [];
    // Para cada aresta, o cruzamento no fim dela e se o percurso é por cima.
    final rotulo = <int, (int, bool)>{};
    for (final e in arestas) {
      for (var idx = 0; idx < n; idx++) {
        final c = pd[idx];
        if (e == c[0]) rotulo[e] = (idx, false);
        if (e == entraSuperior[idx]) rotulo[e] = (idx, true);
      }
    }
    final pares = <int, Map<int, bool>>{};
    for (final e in arestas) {
      final (idx, porCima) = rotulo[e]!;
      pares.putIfAbsent(idx, () => {})[e] = porCima;
    }
    final dt = <int>[];
    for (var impar = 1; impar <= 2 * n; impar += 2) {
      for (final entrada in pares.entries) {
        if (!entrada.value.containsKey(impar)) continue;
        final par = entrada.value.keys.firstWhere((e) => e.isEven);
        dt.add(entrada.value[par]! ? par : -par);
      }
    }
    return dt;
  }

  @override
  bool operator ==(Object outro) {
    if (outro is! Diagrama) return false;
    if (pd.length != outro.pd.length) return false;
    for (var i = 0; i < pd.length; i++) {
      for (var j = 0; j < 4; j++) {
        if (pd[i][j] != outro.pd[i][j]) return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(pd.expand((c) => c));

  @override
  String toString() => pd.map((c) => 'X[${c.join(',')}]').join(' ');
}

/// Um nó ou enlace da biblioteca embutida.
class No {
  /// Nome interno (usado na CLI e na API).
  final String nome;

  /// Notação de Alexander-Briggs (ex.: "3_1").
  final String notacao;

  /// Descrição curta em pt-BR.
  final String descricao;

  /// Código PD (convenção do Knot Atlas).
  final Diagrama diagrama;

  /// Código DT canônico (Knot Atlas).
  final List<int> dt;

  const No(this.nome, this.notacao, this.descricao, this.diagrama, this.dt);
}

/// Biblioteca embutida. Os códigos PD seguem o Knot Atlas; o trevo destro
/// é o espelho do 3_1 do Knot Atlas (que é canhoto), e o cinquefoil destro
/// é o espelho do 5_1 do Knot Atlas.
final Map<String, No> biblioteca = {
  'desno': No(
    'desno',
    '0_1',
    'o desnó: um círculo sem cruzamentos',
    Diagrama([]),
    [],
  ),
  'trevo': No(
    'trevo',
    '3_1',
    'o trevo destro: o nó não trivial mais simples',
    Diagrama([
      [1, 5, 2, 4],
      [3, 1, 4, 6],
      [5, 3, 6, 2],
    ]),
    [4, 6, 2],
  ),
  'trevo_canhoto': No(
    'trevo_canhoto',
    '3_1',
    'o trevo canhoto: o espelho do trevo destro',
    Diagrama([
      [1, 4, 2, 5],
      [3, 6, 4, 1],
      [5, 2, 6, 3],
    ]),
    [4, 6, 2],
  ),
  'oito': No(
    'oito',
    '4_1',
    'o nó em oito: anfiquiral, igual ao seu espelho',
    Diagrama([
      [4, 2, 5, 1],
      [8, 6, 1, 5],
      [6, 3, 7, 4],
      [2, 7, 3, 8],
    ]),
    [4, 6, 8, 2],
  ),
  'cinquefoil': No(
    'cinquefoil',
    '5_1',
    'o cinquefoil destro: o nó toro T(5,2)',
    Diagrama([
      [3, 9, 4, 8],
      [9, 5, 10, 4],
      [5, 1, 6, 10],
      [1, 7, 2, 6],
      [7, 3, 8, 2],
    ]),
    [6, 8, 10, 2, 4],
  ),
  'cinquefoil_canhoto': No(
    'cinquefoil_canhoto',
    '5_1',
    'o cinquefoil canhoto: o espelho do cinquefoil destro',
    Diagrama([
      [1, 6, 2, 7],
      [3, 8, 4, 9],
      [5, 10, 6, 1],
      [7, 2, 8, 3],
      [9, 4, 10, 5],
    ]),
    [6, 8, 10, 2, 4],
  ),
  'cinco_dois': No(
    'cinco_dois',
    '5_2',
    'o nó 5_2: o nó de três torções',
    Diagrama([
      [1, 4, 2, 5],
      [3, 8, 4, 9],
      [5, 10, 6, 1],
      [9, 6, 10, 7],
      [7, 2, 8, 3],
    ]),
    [4, 8, 10, 2, 6],
  ),
  'seis_um': No(
    'seis_um',
    '6_1',
    'o nó 6_1: o nó do estivador, um nó fita',
    Diagrama([
      [1, 4, 2, 5],
      [7, 10, 8, 11],
      [3, 9, 4, 8],
      [9, 3, 10, 2],
      [5, 12, 6, 1],
      [11, 6, 12, 7],
    ]),
    [4, 8, 12, 10, 2, 6],
  ),
  'hopf': No(
    'hopf',
    'L2a1',
    'o enlace de Hopf: dois círculos enlaçados uma vez',
    Diagrama([
      [4, 1, 3, 2],
      [2, 3, 1, 4],
    ]),
    [4, 2],
  ),
};
