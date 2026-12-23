"""Desenha o boneco de palito a partir das juntas guardadas em `boneco.json`.

Uso (precisa de Python com numpy e Pillow):
    python art/desenhar_boneco.py art/Kaya/special_south-east
Regrava `boneco.png` (folha, mesma grade da spritesheet) e `boneco.gif`.

Cada quadro do json tem as juntas em 3D, em pixels: x = direita da tela,
y = na direção da câmera, z = altura. O jogo não usa nada disto.
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

ESCALA = 8
PRETO, CLARO, ESCURO, TRONCO = (22, 16, 26, 255), (214, 214, 220, 255), (112, 112, 122, 255), (166, 166, 174, 255)
CABO, PEDRA, BRANCO = (150, 96, 56, 255), (214, 222, 228, 255), (255, 255, 255, 255)
FUNDO, SOMBRA = (82, 99, 63), (60, 73, 47)


def desenhar(quadro, dados):
    """Um quadro, em pixels do jogo, com fundo transparente."""
    larg, alt = dados["cell"]
    cx, cy = dados["origem"]
    ky, kz = dados["projecao"]
    juntas = {n: np.array(v, float) for n, v in quadro["juntas"].items()}
    tela = {n: np.array([cx + p[0], cy + p[1] * ky - p[2] * kz]) for n, p in juntas.items()}
    im = Image.new("RGBA", (larg * ESCALA, alt * ESCALA))
    d = ImageDraw.Draw(im)

    def tubo(pontos, largura, cor, borda=1.1):
        for w, c in ((largura + 2 * borda, PRETO), (largura, cor)):
            pts = [tuple(((tela[p] if isinstance(p, str) else p) + 0.5) * ESCALA) for p in pontos]
            d.line(pts, fill=c, width=int(w * ESCALA), joint="curve")
            r = w * ESCALA / 2
            for x, y in pts:
                d.ellipse([x - r, y - r, x + r, y + r], fill=c)

    def cabeca():
        n, h = tela["neck"], tela["head"]
        m = (n + (h - n) * 0.55 + np.array([0.5, -4.0])) * ESCALA
        for r, c in ((8.2, PRETO), (7, TRONCO)):
            d.ellipse([m[0] - r * ESCALA, m[1] - r * ESCALA, m[0] + r * ESCALA, m[1] + r * ESCALA], fill=c)
        if quadro["frente"] > -0.15:  # ponto branco = nariz; some quando ela está de costas
            c, r = (h + np.array([0.5, -2.5])) * ESCALA, 1.6 * ESCALA
            d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=BRANCO)

    def lanca():
        t, b = tela["spear_tip"], tela["spear_butt"]
        u = (t - b) / np.hypot(*(t - b))
        n = np.array([-u[1], u[0]])
        tubo(["spear_butt", t - u * 8], 1.9, CABO, 1.0)
        for e, c in ((1.1, PRETO), (0, PEDRA)):
            d.polygon([tuple((z + 0.5) * ESCALA) for z in (t + u * e * 1.6, t - u * 7 + n * (3 + e), t - u * (13 + e), t - u * 7 - n * (3 + e))], fill=c)

    def perna(s, cor):
        return lambda: tubo([s + "_hip", s + "_knee", s + "_ankle", s + "_foot"], 4.8, cor)

    def braco(s, cor):
        return lambda: tubo([s + "_shoulder", s + "_elbow", s + "_wrist"], 3.7, cor)

    def tronco():
        tubo(["hips", "chest", "neck"], 7.5, TRONCO)
        tubo(["left_shoulder", "right_shoulder"], 4.5, TRONCO)

    def y(*n):
        return float(np.mean([juntas[j][1] for j in n]))

    pecas = [
        (quadro["ordem_lanca"], lanca),
        (y("right_knee") - 3, perna("right", CLARO)),
        (y("left_knee") - 3, perna("left", ESCURO)),
        (y("hips", "neck"), tronco),
        (y("right_elbow", "right_wrist") + 1.5, braco("right", CLARO)),
        (y("left_elbow", "left_wrist") + 1.5, braco("left", ESCURO)),
        (y("head") + 0.5, cabeca),
    ]
    for _, peca in sorted(pecas, key=lambda p: p[0]):
        peca()
    a = np.array(im).reshape(alt, ESCALA, larg, ESCALA, 4).transpose(0, 2, 1, 3, 4).reshape(alt, larg, ESCALA**2, 4)
    fim = np.zeros((alt, larg, 4), np.uint8)
    for py, px in zip(*np.nonzero((a[..., 3] > 0).mean(-1) >= 0.5)):
        c = a[py, px][a[py, px][:, 3] > 0]
        cores, n = np.unique(c, axis=0, return_counts=True)
        fim[py, px] = cores[n.argmax()]
    return Image.fromarray(fim)


def salvar_gif(quadros, ms, chao, caminho, sombra=None, zoom=3):
    """GIF em tempo real, ampliado sem borrar, com fundo de grama e sombra."""
    larg, alt = quadros[0].size
    telas = []
    for i, q in enumerate(quadros):
        t = Image.new("RGB", (larg * zoom, alt * zoom), FUNDO)
        x, k = sombra[i] if sombra else (larg / 2, 1)
        ImageDraw.Draw(t).ellipse([(x - 19 * k) * zoom, (chao - 7 * k) * zoom, (x + 19 * k) * zoom, (chao + 7 * k) * zoom], fill=SOMBRA)
        g = q.resize((larg * zoom, alt * zoom), Image.NEAREST)
        t.paste(g, (0, 0), g)
        telas.append(t)
    faixa = Image.new("RGB", (larg * zoom * len(telas[::4]), alt * zoom))
    for j, t in enumerate(telas[::4]):
        faixa.paste(t, (j * larg * zoom, 0))
    cores = faixa.quantize(160)
    prontos = [t.quantize(palette=cores, dither=0) for t in telas]
    prontos[0].save(caminho, save_all=True, append_images=prontos[1:], duration=ms, loop=0, disposal=1)


def folha(quadros, colunas):
    larg, alt = quadros[0].size
    f = Image.new("RGBA", (larg * colunas, alt * -(-len(quadros) // colunas)))
    for i, q in enumerate(quadros):
        f.paste(q, (i % colunas * larg, i // colunas * alt))
    return f


def main(pasta):
    with open(os.path.join(pasta, "boneco.json"), encoding="utf-8") as f:
        dados = json.load(f)
    quadros = [desenhar(q, dados) for q in dados["quadros"]]
    folha(quadros, dados["columns"]).save(os.path.join(pasta, "boneco.png"))
    sombra = [(q["sombra"][0], q["sombra"][1]) for q in dados["quadros"]]
    salvar_gif(quadros, [q["ms"] for q in dados["quadros"]], dados["ground_row"] - 3, os.path.join(pasta, "boneco.gif"), sombra)
    print(f"{len(quadros)} quadros desenhados em {pasta}")


if __name__ == "__main__":
    main(sys.argv[1])
