// ARA 340 — Teoria dos Nós. Linguagem principal: Dart.
// Ponto de entrada da CLI.
//
// Uso:
//   ara340 demo                    mostra a demonstração
//   ara340 --version              mostra a versão
//   ara340 nos                    lista os nós da biblioteca
//   ara340 invariantes <nome>     os invariantes de um nó
//   ara340 alexander <nome>       o polinômio de Alexander
//   ara340 jones <nome>            o polinômio de Jones
//   ara340 serve [--port 3400]    o servidor web (só em 127.0.0.1)

import 'dart:io';

import 'ara340/demo.dart';
import 'ara340/invariantes.dart';
import 'ara340/nos.dart';
import 'ara340/polinomios.dart';
import 'ara340/web.dart';

const versao = 'ARA 340 1.0.0';

void _uso() {
  stderr.writeln('Uso: ara340 <comando> [argumentos]');
  stderr.writeln('Comandos:');
  stderr.writeln('  demo                    mostra a demonstração');
  stderr.writeln('  --version               mostra a versão');
  stderr.writeln('  nos                     lista os nós da biblioteca');
  stderr.writeln('  invariantes <nome>      os invariantes de um nó');
  stderr.writeln('  alexander <nome>        o polinômio de Alexander');
  stderr.writeln('  jones <nome>            o polinômio de Jones');
  stderr.writeln('  serve [--port 3400]     o servidor web (só em 127.0.0.1)');
  stderr.writeln('Nós: ${biblioteca.keys.join(', ')}');
}

Never _erro(String mensagem) {
  stderr.writeln('Erro: $mensagem');
  stderr.writeln('Use "ara340" sem argumentos para ver o uso.');
  exit(1);
}

No _noOuErro(String nome) {
  final no = biblioteca[nome];
  if (no == null) _erro('nó desconhecido: $nome');
  return no;
}

void _mostrarInvariantes(No no) {
  final inv = Invariantes(no.diagrama);
  stdout.writeln('${no.nome} (${no.notacao}) — ${no.descricao}');
  stdout.writeln('  PD: ${no.diagrama}');
  stdout.writeln('  DT: ${no.dt}');
  stdout.writeln('  ${inv.resumo()}');
  stdout.writeln('  Alexander: ${inv.alexander.exibir('t')}');
  stdout.writeln('  Jones: ${exibirJones(inv.jones)}');
  stdout.writeln('  identificado como: ${inv.identificar()}');
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    _uso();
    exit(1);
  }
  final comando = args[0];
  switch (comando) {
    case 'demo':
      if (args.length != 1) _erro('demo não recebe argumentos');
      stdout.writeln(textoDemo());
    case '--version':
    case '-v':
      if (args.length != 1) _erro('--version não recebe argumentos');
      stdout.writeln(versao);
    case 'nos':
      if (args.length != 1) _erro('nos não recebe argumentos');
      for (final no in biblioteca.values) {
        stdout.writeln(
          '${no.nome.padRight(18)} ${no.notacao.padRight(5)} '
          '${no.descricao}',
        );
      }
    case 'invariantes':
      if (args.length != 2) _erro('uso: ara340 invariantes <nome>');
      _mostrarInvariantes(_noOuErro(args[1]));
    case 'alexander':
      if (args.length != 2) _erro('uso: ara340 alexander <nome>');
      final no = _noOuErro(args[1]);
      stdout.writeln(
        'Alexander de ${no.nome}: '
        '${Invariantes(no.diagrama).alexander.exibir('t')}',
      );
    case 'jones':
      if (args.length != 2) _erro('uso: ara340 jones <nome>');
      final no = _noOuErro(args[1]);
      stdout.writeln(
        'Jones de ${no.nome}: ${exibirJones(Invariantes(no.diagrama).jones)}',
      );
    case 'serve':
      var porta = 3400;
      for (var i = 1; i < args.length; i++) {
        if (args[i] == '--port' && i + 1 < args.length) {
          porta = int.tryParse(args[i + 1]) ??
              _erro('porta inválida: ${args[i + 1]}');
          i++;
        } else {
          _erro('argumento inválido: ${args[i]} (uso: serve [--port 3400])');
        }
      }
      await servir(porta);
    default:
      _erro('comando desconhecido: $comando');
  }
}
