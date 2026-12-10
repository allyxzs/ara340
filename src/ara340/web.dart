// ARA 340 — Teoria dos Nós.
// Servidor web (só em 127.0.0.1) e o diagrama do trevo em SVG.
//
// O SVG é construído à mão em código: o trevo como fecho da trança σ₁³ —
// duas hebras que se torcem três vezes, fechadas por dois arcos laterais.
// Nos três cruzamentos, a hebra de baixo tem uma falha, para que a de
// cima pareça passar por cima.

import 'dart:io';
import 'dart:math' as math;

import 'invariantes.dart';
import 'json.dart';
import 'nos.dart';
import 'polinomios.dart';

/// Gera o diagrama do trevo destro em SVG (texto completo, com quebra de
/// linha no fim).
String graficoSvg() {
  // Região da torção: y de 90 a 390, centro x = 320, amplitude 90.
  const centroX = 320.0;
  const topoY = 90.0;
  const baseY = 390.0;
  const amplitude = 90.0;
  const raioFalha = 18.0;

  // Cruzamentos (x, y) e qual hebra está por baixo em cada um.
  final cruzamentos = <(double, double, String)>[
    (centroX, 140.0, 'B'),
    (centroX, 240.0, 'A'),
    (centroX, 340.0, 'B'),
  ];

  // Amostra a curva fechada: hebra A descendo, fecho direito subindo,
  // hebra B descendo, fecho esquerdo subindo. Cada ponto leva um
  // indicador "desenhar" (falso dentro de uma falha).
  final pontos = <(double, double, bool)>[];

  bool longeDeFalha(double x, double y, String hebra) {
    for (final (cx, cy, porBaixo) in cruzamentos) {
      if (porBaixo != hebra) continue;
      final dx = x - cx;
      final dy = y - cy;
      if (dx * dx + dy * dy < raioFalha * raioFalha) return false;
    }
    return true;
  }

  void amostrarHebra(String hebra, int passos) {
    for (var k = 0; k <= passos; k++) {
      final t = k / passos;
      final cosseno = math.cos(3 * math.pi * t);
      final x = hebra == 'A'
          ? centroX - amplitude * cosseno
          : centroX + amplitude * cosseno;
      final y = topoY + (baseY - topoY) * t;
      pontos.add((x, y, longeDeFalha(x, y, hebra)));
    }
  }

  void amostrarBezier(
    double x0,
    double y0,
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
    int passos,
  ) {
    for (var k = 0; k <= passos; k++) {
      final t = k / passos;
      final u = 1 - t;
      final x = u * u * u * x0 +
          3 * u * u * t * x1 +
          3 * u * t * t * x2 +
          t * t * t * x3;
      final y = u * u * u * y0 +
          3 * u * u * t * y1 +
          3 * u * t * t * y2 +
          t * t * t * y3;
      pontos.add((x, y, true));
    }
  }

  amostrarHebra('A', 240);
  // Fecho direito: de (410, 390) a (410, 90), abaulando para a direita.
  amostrarBezier(410, 390, 545, 390, 545, 90, 410, 90, 80);
  amostrarHebra('B', 240);
  // Fecho esquerdo: de (230, 390) a (230, 90), abaulando para a esquerda.
  amostrarBezier(230, 390, 95, 390, 95, 90, 230, 90, 80);

  // Monta o caminho: "M" a cada início de trecho, "L" nos demais pontos.
  // A curva é fechada, por isso o primeiro e o último trecho (separados
  // só pela linearização) formam um só arco: funde-os.
  final trechos = <List<(double, double)>>[];
  var atual = <(double, double)>[];
  for (final (x, y, desenhar) in pontos) {
    if (!desenhar) {
      if (atual.isNotEmpty) {
        trechos.add(atual);
        atual = <(double, double)>[];
      }
      continue;
    }
    atual.add((x, y));
  }
  if (atual.isNotEmpty) trechos.add(atual);
  if (trechos.length > 1) {
    final fundido = [...trechos.removeLast(), ...trechos.removeAt(0)];
    trechos.insert(0, fundido);
  }
  final caminho = StringBuffer();
  for (final trecho in trechos) {
    for (var k = 0; k < trecho.length; k++) {
      final (x, y) = trecho[k];
      final xs = x.toStringAsFixed(1);
      final ys = y.toStringAsFixed(1);
      caminho.write(k == 0 ? 'M$xs,$ys ' : 'L$xs,$ys ');
    }
  }

  final marcadores = StringBuffer();
  for (final (cx, cy, _) in cruzamentos) {
    marcadores.write(
      '  <circle cx="${cx.toStringAsFixed(0)}" cy="${cy.toStringAsFixed(0)}" '
      'r="4" fill="#c0392b"/>\n',
    );
  }

  // A legenda usa os invariantes calculados de verdade (não texto fixo).
  final invTrevo = Invariantes(biblioteca['trevo']!.diagrama);
  final legenda =
      'Alexander ${invTrevo.alexander.exibir('t')} · '
      'Jones ${exibirJones(invTrevo.jones)} · '
      'gênero ${invTrevo.genero} · determinante ${invTrevo.determinante}';

  return '''<svg xmlns="http://www.w3.org/2000/svg" width="640" height="480" viewBox="0 0 640 480">
  <rect width="640" height="480" fill="#f7f5ef"/>
  <text x="320" y="42" text-anchor="middle" font-family="Georgia, serif" font-size="26" fill="#1e3a5f">Trevo destro (3_1)</text>
  <text x="320" y="68" text-anchor="middle" font-family="Georgia, serif" font-size="14" fill="#5a6b7f">fecho da trança σ₁³ — três cruzamentos, writhe +3</text>
  <path d="${caminho.toString().trim()}" fill="none" stroke="#1e3a5f" stroke-width="5" stroke-linecap="round"/>
${marcadores.toString().trimRight()}
  <text x="320" y="452" text-anchor="middle" font-family="Georgia, serif" font-size="14" fill="#1e3a5f">$legenda</text>
</svg>
''';
}

/// A página inicial (HTML).
String paginaHtml() {
  final itens = StringBuffer();
  for (final no in biblioteca.values) {
    final inv = Invariantes(no.diagrama);
    itens.write(
      '    <li><a href="/api/invariantes?no=${no.nome}">${no.nome}</a> '
      '(${no.notacao}) — ${no.descricao}; ${inv.resumo()}.</li>\n',
    );
  }
  return '''<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<title>ARA 340 — Teoria dos Nós</title>
<style>
body { font-family: Georgia, serif; max-width: 760px; margin: 2em auto; padding: 0 1em; color: #1e3a5f; background: #f7f5ef; }
h1 { font-size: 1.8em; }
code { background: #e8e4d8; padding: 0.1em 0.3em; }
a { color: #c0392b; }
img { max-width: 100%; border: 1px solid #d8d2c0; background: #fff; }
</style>
</head>
<body>
<h1>ARA 340 — Teoria dos Nós</h1>
<p><em>Todo nó tem um invariante.</em></p>
<p>Um agente de teoria dos nós em Dart: códigos PD e DT, writhe, círculos
de Seifert e gênero, polinômios de Alexander e de Jones, número de enlace
e identificação pela tupla de invariantes.</p>
<h2>Diagrama do trevo</h2>
<img src="/api/grafico.svg" alt="Diagrama do trevo destro" width="640" height="480">
<h2>Biblioteca</h2>
<ul>
${itens.toString().trimRight()}
</ul>
<h2>API</h2>
<ul>
<li><code>GET /api/nos</code> — a biblioteca inteira.</li>
<li><code>GET /api/invariantes?no=trevo</code> — os invariantes de um nó.</li>
<li><code>GET /api/alexander?no=trevo</code> — o polinômio de Alexander.</li>
<li><code>GET /api/jones?no=trevo</code> — o polinômio de Jones.</li>
<li><code>GET /api/grafico.svg</code> — o diagrama do trevo em SVG.</li>
</ul>
<p>Servidor só local (<code>127.0.0.1</code>).</p>
</body>
</html>
''';
}

/// JSON com os invariantes de um nó.
String jsonInvariantes(No no) {
  final inv = Invariantes(no.diagrama);
  final campos = <String, String>{
    'nome': valorJson(no.nome),
    'notacao': valorJson(no.notacao),
    'descricao': valorJson(no.descricao),
    'cruzamentos': valorJson(inv.cruzamentos),
    'writhe': valorJson(inv.writhe),
    'componentes': valorJson(inv.componentes),
    'circulosSeifert': valorJson(inv.circulosSeifert),
    'genero': valorJson(inv.genero),
    'determinante': valorJson(inv.determinante),
    'alexander': valorJson(inv.alexander.exibir('t')),
    'jones': valorJson(exibirJones(inv.jones)),
    'codigoDT': valorJson(inv.codigoDT),
    'identificadoComo': valorJson(inv.identificar()),
    'pd': valorJson(no.diagrama.pd),
  };
  if (inv.componentes == 2) {
    campos['numeroEnlace'] = valorJson(inv.numeroEnlace);
  }
  return objetoJson(campos);
}

/// JSON com a biblioteca inteira.
String jsonNos() {
  final itens = biblioteca.values.map((no) {
    return objetoJson({
      'nome': valorJson(no.nome),
      'notacao': valorJson(no.notacao),
      'descricao': valorJson(no.descricao),
      'pd': valorJson(no.diagrama.pd),
      'codigoDT': valorJson(no.dt),
    });
  }).join(', ');
  return '[$itens]';
}

void _responderJson(HttpResponse resp, int codigo, String corpo) {
  resp
    ..statusCode = codigo
    ..headers.contentType =
        ContentType('application', 'json', charset: 'utf-8')
    ..write(corpo)
    ..close();
}

void _responderErro(HttpResponse resp, int codigo, String mensagem) {
  _responderJson(resp, codigo, objetoJson({'erro': valorJson(mensagem)}));
}

/// Serve o ARA 340 em 127.0.0.1 na porta dada. Bloqueia até o servidor
/// ser interrompido.
Future<void> servir(int porta) async {
  final servidor =
      await HttpServer.bind(InternetAddress.loopbackIPv4, porta);
  stdout.writeln('ARA 340 servindo em http://127.0.0.1:$porta');
  stdout.writeln('Pressione Ctrl+C para parar.');
  await for (final req in servidor) {
    final resp = req.response;
    try {
      if (req.method != 'GET') {
        resp.headers.add('Allow', 'GET');
        _responderErro(resp, 405, 'método não permitido: use GET');
        continue;
      }
      final caminho = req.uri.path;
      if (caminho == '/') {
        resp
          ..statusCode = 200
          ..headers.contentType = ContentType('text', 'html', charset: 'utf-8')
          ..write(paginaHtml())
          ..close();
        continue;
      }
      if (caminho == '/api/nos') {
        _responderJson(resp, 200, jsonNos());
        continue;
      }
      if (caminho == '/api/grafico.svg') {
        resp
          ..statusCode = 200
          ..headers.contentType =
              ContentType('image', 'svg+xml', charset: 'utf-8')
          ..write(graficoSvg())
          ..close();
        continue;
      }
      if (caminho == '/api/invariantes' ||
          caminho == '/api/alexander' ||
          caminho == '/api/jones') {
        final nome = req.uri.queryParameters['no'];
        if (nome == null || nome.isEmpty) {
          _responderErro(
            resp,
            400,
            'parâmetro "no" ausente: use ?no=trevo',
          );
          continue;
        }
        final no = biblioteca[nome];
        if (no == null) {
          _responderErro(resp, 400, 'nó desconhecido: $nome');
          continue;
        }
        if (caminho == '/api/invariantes') {
          _responderJson(resp, 200, jsonInvariantes(no));
        } else if (caminho == '/api/alexander') {
          final inv = Invariantes(no.diagrama);
          _responderJson(
            resp,
            200,
            objetoJson({
              'nome': valorJson(no.nome),
              'alexander': valorJson(inv.alexander.exibir('t')),
              'termos': valorJson(
                inv.alexander.termos.map(
                  (k, v) => MapEntry(k.toString(), v),
                ),
              ),
            }),
          );
        } else {
          final inv = Invariantes(no.diagrama);
          _responderJson(
            resp,
            200,
            objetoJson({
              'nome': valorJson(no.nome),
              'jones': valorJson(exibirJones(inv.jones)),
              'termos': valorJson(
                inv.jones.map((k, v) => MapEntry(k.toString(), v)),
              ),
            }),
          );
        }
        continue;
      }
      _responderErro(resp, 404, 'rota desconhecida: $caminho');
    } catch (e) {
      // Mensagem genérica: o detalhe da exceção pode conter texto
      // arbitrário (inclusive o SVG inteiro) e não deve ser ecoado.
      stderr.writeln('erro interno: $e');
      try {
        _responderErro(resp, 500, 'erro interno');
      } catch (_) {
        // A resposta já estava comprometida; só a fecha.
        try {
          await resp.close();
        } catch (_) {}
      }
    }
  }
}
