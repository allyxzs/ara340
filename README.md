# ARA 340 — Teoria dos Nós

![ARA 340](assets/logo.svg)

> **Todo nó tem um invariante.**

Um agente de **teoria dos nós** em [Dart](https://dart.dev), sem dependências
externas: ele representa nós e enlaces por código PD e código DT, calcula
writhe, círculos de Seifert e gênero, os polinômios de Alexander e de Jones,
o número de enlace e o determinante — e identifica um diagrama entre os nós
da biblioteca pela tupla de invariantes.

| | |
|---|---|
| **Versão** | 1.0.0 |
| **Linguagem** | Dart (stdlib: `dart:io`, `dart:math`, `dart:convert`) |
| **Porta web** | 3400 (só em `127.0.0.1`) |
| **Licença** | MIT |

## Demonstração

```text
ARA 340 — Teoria dos Nós
Todo nó tem um invariante.

Biblioteca (9 diagramas):
  desno              0_1   0 cruzamentos, writhe 0, 1 componente, 1 círculo de Seifert, gênero 0, determinante 1
  trevo              3_1   3 cruzamentos, writhe +3, 1 componente, 2 círculos de Seifert, gênero 1, determinante 3
  trevo_canhoto      3_1   3 cruzamentos, writhe -3, 1 componente, 2 círculos de Seifert, gênero 1, determinante 3
  oito               4_1   4 cruzamentos, writhe 0, 1 componente, 3 círculos de Seifert, gênero 1, determinante 5
  cinquefoil         5_1   5 cruzamentos, writhe +5, 1 componente, 2 círculos de Seifert, gênero 2, determinante 5
  cinquefoil_canhoto 5_1   5 cruzamentos, writhe -5, 1 componente, 2 círculos de Seifert, gênero 2, determinante 5
  cinco_dois         5_2   5 cruzamentos, writhe -5, 1 componente, 4 círculos de Seifert, gênero 1, determinante 7
  seis_um            6_1   6 cruzamentos, writhe -2, 1 componente, 5 círculos de Seifert, gênero 1, determinante 9
  hopf               L2a1  2 cruzamentos, writhe -2, 2 componentes, 2 círculos de Seifert, gênero 0, determinante 2, enlace -1

Polinômios:
  trevo       Alexander t - 1 + t⁻¹; Jones q⁻¹ + q⁻³ - q⁻⁴
  oito        Alexander -t + 3 - t⁻¹; Jones q² - q + 1 - q⁻¹ + q⁻²
  cinquefoil  Alexander t² - t + 1 - t⁻¹ + t⁻²; Jones q⁻² + q⁻⁴ - q⁻⁵ + q⁻⁶ - q⁻⁷
  hopf        Alexander t - 1; Jones -q^(5/2) - q^(1/2)

Identificação pela tupla de invariantes:
  o diagrama do trevo é identificado como "trevo".
  o espelho do trevo é identificado como "trevo_canhoto".
  o diagrama do oito é identificado como "oito".

Gênero (algoritmo de Seifert):
  trevo       2 círculos de Seifert, gênero 1
  oito        3 círculos de Seifert, gênero 1
  cinquefoil  2 círculos de Seifert, gênero 2
  seis_um     5 círculos de Seifert, gênero 1

Servidor web em http://127.0.0.1:3400 (só local).
```

## Instalação

É preciso o Dart SDK (>= 3.0). No Ubuntu:

```sh
# Baixe o zip oficial do canal estável e extraia em ~/dart-sdk
curl -O https://storage.googleapis.com/dart-archive/channels/stable/release/latest/sdk/dartsdk-linux-x64-release.zip
unzip dartsdk-linux-x64-release.zip -d ~
export PATH="$HOME/dart-sdk/bin:$PATH"
dart --version   # Dart SDK version: 3.14.3 (stable) ou superior
```

Depois, clone o repositório e rode:

```sh
git clone https://github.com/allyxzs/ara340.git
cd ara340
make test        # 115 testes
make demo        # a demonstração
./bin/ara340 --version   # ARA 340 1.0.0
```

## Uso (CLI)

```sh
./bin/ara340 demo                    # a demonstração
./bin/ara340 --version               # ARA 340 1.0.0
./bin/ara340 nos                     # lista os nós da biblioteca
./bin/ara340 invariantes trevo       # os invariantes do trevo
./bin/ara340 alexander oito          # o polinômio de Alexander do oito
./bin/ara340 jones cinquefoil        # o polinômio de Jones do cinquefoil
./bin/ara340 serve                   # o servidor web em 127.0.0.1:3400
./bin/ara340 serve --port 3401       # o servidor noutra porta
```

Uso inválido sai com código 1 e mensagem em português:

```sh
$ ./bin/ara340 invariantes inexistente
Erro: nó desconhecido: inexistente
Use "ara340" sem argumentos para ver o uso.
```

## Servidor web

O servidor escuta **só em `127.0.0.1`** (`HttpServer.bind` com
`InternetAddress.loopbackIPv4`) e nunca expõe nada na rede local.

| Rota | Descrição |
|---|---|
| `GET /` | página inicial, com o diagrama do trevo e a biblioteca |
| `GET /api/nos` | a biblioteca inteira (PD e DT de cada nó) |
| `GET /api/invariantes?no=trevo` | os invariantes de um nó |
| `GET /api/alexander?no=trevo` | o polinômio de Alexander |
| `GET /api/jones?no=trevo` | o polinômio de Jones |
| `GET /api/grafico.svg` | o diagrama do trevo em SVG |

Contrato de erros: parâmetro `no` ausente ou nó desconhecido devolve
**400**; rota desconhecida, **404**; método diferente de GET, **405**
(com cabeçalho `Allow: GET`).

```sh
$ curl -s "http://127.0.0.1:3400/api/invariantes?no=trevo"
{"nome": "trevo", "notacao": "3_1", "descricao": "o trevo destro: o nó não trivial mais simples", "cruzamentos": 3, "writhe": 3, "componentes": 1, "circulosSeifert": 2, "genero": 1, "determinante": 3, "alexander": "t - 1 + t⁻¹", "jones": "q⁻¹ + q⁻³ - q⁻⁴", "codigoDT": [4, 6, 2], "identificadoComo": "trevo", "pd": [[1, 5, 2, 4], [3, 1, 4, 6], [5, 3, 6, 2]]}

$ curl -s "http://127.0.0.1:3400/api/alexander?no=oito"
{"nome": "oito", "alexander": "-t + 3 - t⁻¹", "termos": {"-1": -1, "0": 3, "1": -1}}

$ curl -s "http://127.0.0.1:3400/api/jones?no=cinquefoil"
{"nome": "cinquefoil", "jones": "q⁻² + q⁻⁴ - q⁻⁵ + q⁻⁶ - q⁻⁷", "termos": {"-4": 1, "-8": 1, "-10": -1, "-12": 1, "-14": -1}}

$ curl -s "http://127.0.0.1:3400/api/invariantes"
{"erro": "parâmetro \"no\" ausente: use ?no=trevo"}
```

## A biblioteca

| Nome | Notação | O que é |
|---|---|---|
| `desno` | 0_1 | o desnó: um círculo sem cruzamentos |
| `trevo` | 3_1 | o trevo destro: o nó não trivial mais simples |
| `trevo_canhoto` | 3_1 | o trevo canhoto: o espelho do trevo destro |
| `oito` | 4_1 | o nó em oito: anfiquiral, igual ao seu espelho |
| `cinquefoil` | 5_1 | o cinquefoil destro: o nó toro T(5,2) |
| `cinquefoil_canhoto` | 5_1 | o cinquefoil canhoto: o espelho do cinquefoil destro |
| `cinco_dois` | 5_2 | o nó 5_2: o nó de três torções |
| `seis_um` | 6_1 | o nó 6_1: o nó do estivador, um nó fita |
| `hopf` | L2a1 | o enlace de Hopf: dois círculos enlaçados uma vez |

![Diagrama do trevo](assets/grafico.svg)

![Demonstração](assets/demo.gif)

## Os invariantes

### Códigos PD e DT

Um diagrama é dado pelo seu **código PD** (planar diagram, convenção do
[Knot Atlas](https://katlas.org)): cada cruzamento é `X[i,j,k,l]`, onde `i`
é a aresta inferior entrante e `j, k, l` seguem no sentido anti-horário; a
hebra inferior vai de `i` a `k` e a hebra superior liga `j` a `l`. As
arestas são numeradas ao longo do percurso de cada componente. O **código
DT** é a lista dos rótulos pares emparelhados com os ímpares 1, 3, 5, …,
com sinal negativo quando o percurso passa por baixo do cruzamento; ele
depende do ponto de partida (uma rotação cíclica), e a biblioteca guarda o
representante do Knot Atlas.

O **sinal** de um cruzamento é +1 quando a hebra superior vai de `l` para
`j`, e −1 quando vai de `j` para `l`. O **writhe** é a soma dos sinais.

### Círculos de Seifert e gênero

A **suavização de Seifert** liga, em cada cruzamento, a hebra inferior
entrante à hebra superior saliente e a hebra superior entrante à hebra
inferior saliente, respeitando a orientação. Os **círculos de Seifert** são
os ciclos dessa suavização; o **gênero** da superfície de Seifert é
`g = (2 − μ − s + c) / 2`, com `μ` componentes, `s` círculos de Seifert e
`c` cruzamentos.

### Polinômio de Alexander

Calculado pela **matriz de Alexander** da apresentação de Wirtinger, por
derivadas de Fox: num cruzamento positivo, com `a` o arco inferior
entrante, `b` o arco superior e `c` o arco inferior saliente, a linha é
`a: t`, `b: 1 − t`, `c: −1`; num cruzamento negativo, `a: t⁻¹`,
`b: 1 − t⁻¹`, `c: −1`. Apaga-se uma linha e uma coluna e toma-se o
determinante do menor; o resultado é o polinômio de Alexander a menos de
unidade — o mesmo que `det(V − t·Vᵀ)` da matriz de Seifert — normalizado
para a forma simétrica com `Δ(1) = 1`. O **determinante** do nó é
`|Δ(−1)|`. Para o enlace de Hopf, o polinômio de uma variável é `t − 1`
(Δ(1) = 0, como deve ser para um enlace de 2 componentes).

### Polinômio de Jones

Calculado pela **soma de estados do bracket de Kauffman**:
`⟨D⟩ = Σ A^(#A − #B) · (−A² − A⁻²)^(laços − 1)`, onde o A-smoothing une
`(i—l)` e `(k—j)` e o B-smoothing une `(i—j)` e `(k—l)`, na convenção do
Knot Atlas. Depois normaliza-se pelo writhe, `f = (−A)^(3·writhe) · ⟨D⟩`,
com `A = q^(−1/4)`. Para nós o resultado é um polinômio em `q`; para o
enlace de Hopf, um polinômio em `q^(1/2)` (expoentes semi-inteiros).

### Identificação

Um diagrama é identificado entre os nós da biblioteca pela tupla
(cruzamentos, writhe, componentes, círculos de Seifert, gênero,
determinante, Alexander, Jones). O espelho de um diagrama tem o Jones com
`q → q⁻¹` e o writhe trocado de sinal; o oito é anfiquiral — o seu espelho
identifica-se como ele próprio.

## Valores verificados

Contra as tabelas padrão (Knot Atlas / KnotInfo), na convenção do Knot
Atlas para os códigos PD:

| Nó | Cruz. | Writhe | Gênero | Det. | Alexander | Jones |
|---|---|---|---|---|---|---|
| desnó | 0 | 0 | 0 | 1 | 1 | 1 |
| trevo | 3 | +3 | 1 | 3 | `t − 1 + t⁻¹` | `q⁻¹ + q⁻³ − q⁻⁴` |
| trevo canhoto | 3 | −3 | 1 | 3 | `t − 1 + t⁻¹` | `q + q³ − q⁴` |
| oito | 4 | 0 | 1 | 5 | `−t + 3 − t⁻¹` | `q² − q + 1 − q⁻¹ + q⁻²` |
| cinquefoil | 5 | +5 | 2 | 5 | `t² − t + 1 − t⁻¹ + t⁻²` | `q⁻² + q⁻⁴ − q⁻⁵ + q⁻⁶ − q⁻⁷` |
| 5_2 | 5 | −5 | 1 | 7 | `2t − 3 + 2t⁻¹` | `q − q² + 2q³ − q⁴ + q⁵ − q⁶` |
| 6_1 | 6 | −2 | 1 | 9 | `−2t + 5 − 2t⁻¹` | `q⁴ − q³ + q² − 2q + 2 − q⁻¹ + q⁻²` |
| Hopf | 2 | −2 | 0 | 2 | `t − 1` | `−q^(5/2) − q^(1/2)` |

O enlace de Hopf tem 2 componentes e **número de enlace −1** (os dois
cruzamentos são entre componentes distintas e ambos têm sinal −1).

### Uma nota sobre destreza

As tabelas padrão **discordam entre si sobre a destreza** de muitos nós
quirais: o diagrama do Knot Atlas é, para 139 dos 229 nós quirais até 10
cruzamentos, o espelho do diagrama do KnotInfo. Os valores acima seguem o
**código PD do Knot Atlas**, que é o que a biblioteca guarda — por isso o
Jones do 6_1 aqui é o espelho do valor listado na página do Knot Atlas, e
o do 5_2 coincide com o do artigo que o calcula a partir do mesmo
diagrama. A convenção está documentada aqui para que qualquer divergência
seja um espelho, nunca um erro de conta: o trevo destro tem writhe +3 e
Jones `q⁻¹ + q⁻³ − q⁻⁴`, e o seu espelho tem writhe −3 e Jones
`q + q³ − q⁴`.

## O diagrama em SVG

O `assets/grafico.svg` é **construído à mão em código** (não é uma imagem
externa): o trevo como fecho da trança σ₁³ — duas hebras que se torcem
três vezes, fechadas por dois arcos laterais — com uma falha na hebra de
baixo em cada cruzamento. O gerador vive em `src/ara340/web.dart` (a mesma
função serve a rota `/api/grafico.svg`) e `tools/gerar_svg.dart` grava o
arquivo; o teste compara o arquivo byte a byte com o gerador (o gerador
emite quebra de linha no fim, como o editor web do GitHub sempre salva).

```sh
dart tools/gerar_svg.dart   # regrava assets/grafico.svg
```

## Testes

```sh
make test    # 115 testes, sem dependências externas
make build   # compila o executável em build/
```

Os testes conferem todos os valores da tabela acima, os códigos DT, o
espelho (o trevo espelhado identifica-se como canhoto; o oito, como ele
próprio), a identificação de cada nó da biblioteca, o demo e o SVG
(3 trechos, um por falha nos cruzamentos).

## Estrutura

```text
.
├── README.md
├── LICENSE
├── CHANGELOG.md
├── Makefile
├── bin/ara340                  # lançador (shell)
├── src/
│   ├── main.dart                # CLI
│   └── ara340/
│       ├── nos.dart             # PD, DT, componentes, sinais, Seifert, biblioteca
│       ├── invariantes.dart     # o agregado de invariantes e a identificação
│       ├── polinomios.dart      # Laurent, Alexander (Fox), Jones (bracket)
│       ├── demo.dart            # o texto da demonstração
│       ├── json.dart            # JSON montado à mão
│       └── web.dart             # servidor HTTP e o gerador do SVG
├── tests/test_ara340.dart       # harness de testes (check, sem pacotes)
├── tools/
│   ├── gerar_svg.dart           # grava assets/grafico.svg
│   └── make_gifs.py             # gera demo.gif e print.png (PIL, texto real)
└── assets/
    ├── logo.svg
    ├── grafico.svg              # diagrama do trevo, gerado pelo projeto
    ├── demo.gif                 # terminal simulado com o demo real
    └── print.png
```

## Licença

MIT — ver [LICENSE](LICENSE). Crédito a
[allyxzs](https://github.com/allyxzs).
