#!/usr/bin/env python3
"""ARA 340 — Teoria dos Nós.
Gera assets/demo.gif e assets/print.png: um terminal simulado com o texto
REAL da demonstração (obtido rodando o programa), 820x560, 8 quadros.
Uso: python3 tools/make_gifs.py
"""
import hashlib
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
LARGURA, ALTURA = 820, 560
N_QUADROS = 8
COR_FUNDO = (16, 24, 40)
COR_TEXTO = (220, 228, 235)
COR_TITULO = (255, 200, 87)
COR_PROMPT = (110, 220, 130)


def obter_demo():
    r = subprocess.run(
        ["dart", "src/main.dart", "demo"],
        cwd=RAIZ, capture_output=True, text=True, check=True,
    )
    linhas = r.stdout.splitlines()
    return linhas


def carregar_fonte(tamanho):
    for caminho in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
    ):
        try:
            return ImageFont.truetype(caminho, tamanho)
        except OSError:
            continue
    return ImageFont.load_default()


def desenhar_terminal(linhas, ate_linha, com_cursor=True):
    img = Image.new("RGB", (LARGURA, ALTURA), COR_FUNDO)
    d = ImageDraw.Draw(img)
    fonte = carregar_fonte(10)
    fonte_titulo = carregar_fonte(13)
    d.text((24, 12), "ARA 340 — Teoria dos Nós", font=fonte_titulo, fill=COR_TITULO)
    d.text((24, 36), "$ ./bin/ara340 demo", font=fonte, fill=COR_PROMPT)
    y = 58
    for i, linha in enumerate(linhas[:ate_linha]):
        d.text((24, y), linha, font=fonte, fill=COR_TEXTO)
        y += 14
        if y > ALTURA - 20:
            break
    if com_cursor:
        d.rectangle([24, y + 1, 32, y + 12], fill=COR_TEXTO)
    return img


def main():
    linhas = obter_demo()
    assert len(linhas) == 32, f"demo tem {len(linhas)} linhas, esperado 32"
    # O GIF revela o demo progressivamente, em 8 quadros.
    passo = len(linhas) / N_QUADROS
    quadros = []
    for q in range(N_QUADROS):
        ate = min(len(linhas), int((q + 1) * passo))
        quadros.append(desenhar_terminal(linhas, ate, com_cursor=(q % 2 == 0)))
    gif = RAIZ / "assets" / "demo.gif"
    quadros[0].save(
        gif, save_all=True, append_images=quadros[1:],
        duration=450, loop=0,
    )
    # O print mostra o demo completo.
    png = RAIZ / "assets" / "print.png"
    desenhar_terminal(linhas, len(linhas), com_cursor=False).save(png)
    for caminho in (gif, png):
        dados = caminho.read_bytes()
        print(f"{caminho.name}: {len(dados)} bytes, MD5 {hashlib.md5(dados).hexdigest()}")


if __name__ == "__main__":
    sys.exit(main())
