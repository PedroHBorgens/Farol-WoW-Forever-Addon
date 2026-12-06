"""Arte própria do visual novo (3.53): cantos arredondados, borda fina, sombra e o atlas de ícones.
Own art for the new look: rounded fill, thin edge, soft shadow and the icon atlas. Tudo branco: o jogo pinta por cor.
Uso / usage:  node assets/media/make_icons.js && python3 assets/media/make_media.py
"""
import os
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "Farol", "Media")
S = 4  # supersampling

def save(im, name):
    im.save(os.path.join(OUT, name + ".tga"), compression=None)  # 32 bits, sem compressão

def rounded(size, radius, stroke=None):
    big = Image.new("L", (size * S, size * S), 0)
    d = ImageDraw.Draw(big)
    d.rounded_rectangle((0, 0, size * S - 1, size * S - 1), radius * S, fill=255)
    if stroke:
        w = stroke * S
        d.rounded_rectangle((w, w, size * S - 1 - w, size * S - 1 - w), max(1, (radius - stroke) * S), fill=0)
    a = big.resize((size, size), Image.LANCZOS)
    im = Image.new("RGBA", (size, size), (255, 255, 255, 0)); im.putalpha(a)
    return im

# Cartão: 64x64, raio 16 (no jogo o canto aparece com 8 px: 2 px de textura por px de tela)
save(rounded(64, 16), "Round")
save(rounded(64, 16, stroke=2), "RoundEdge")
# Sombra: quadrado com borda esfumada (canto de 16 px usado com 16 px na tela, fora do cartão)
sh = Image.new("L", (64, 64), 0); ImageDraw.Draw(sh).rounded_rectangle((16, 16, 47, 47), 8, fill=200)
sh = sh.filter(ImageFilter.GaussianBlur(6))
im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); im.putalpha(sh); save(im, "Shadow")
# Ícones
icons = Image.open(os.path.join(HERE, "Icons.png")).convert("RGBA")
r, g, b, a = icons.split()
white = Image.new("RGBA", icons.size, (255, 255, 255, 0)); white.putalpha(a)
save(white, "Icons")
print("ok")
