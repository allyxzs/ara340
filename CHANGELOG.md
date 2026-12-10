# Changelog — ARA 340

Todas as mudanças notáveis deste projeto.

## [1.0.0] — 2026-12-10

- Primeira versão: agente de teoria dos nós em Dart, sem dependências externas.
- Representação por código PD (convenção do Knot Atlas) e código DT.
- Biblioteca com 9 diagramas: desnó, trevo destro e canhoto, oito,
  cinquefoil destro e canhoto, 5_2, 6_1 e enlace de Hopf.
- Invariantes: número de cruzamentos, writhe, número de componentes,
  número de enlace, círculos de Seifert, gênero, polinômio de Alexander,
  polinômio de Jones, determinante e identificação pela tupla de invariantes.
- CLI (`demo`, `--version`, `nos`, `invariantes`, `alexander`, `jones`,
  `serve`) e servidor web só em 127.0.0.1 (porta 3400).
- Diagrama do trevo em SVG construído à mão em código (fecho da trança σ₁³).
