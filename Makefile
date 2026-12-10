# ARA 340 — Teoria dos Nós
# Uso: make build | make test | make demo | make version | make serve

DART ?= dart
SRC = src/main.dart

.PHONY: build test demo version serve svg clean

build:
	mkdir -p build
	$(DART) compile exe $(SRC) -o build/ara340

test:
	$(DART) tests/test_ara340.dart

demo:
	$(DART) $(SRC) demo

version:
	$(DART) $(SRC) --version

serve:
	$(DART) $(SRC) serve

svg:
	$(DART) tools/gerar_svg.dart

clean:
	rm -rf build
