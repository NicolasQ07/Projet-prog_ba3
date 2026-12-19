#!/usr/bin/env python3
"""Genere les fichiers Cell.bin de test, valides et corrompus."""

import struct, os, random

DOSSIER = "tests"
os.makedirs(DOSSIER, exist_ok=True)

def gen(nom, W, H, nb_pixels, swap=False, motif=None):
    """Ecrit un fichier : entete (H,W) puis nb_pixels octets."""
    fmt = '>I' if swap else '<I'
    chemin = os.path.join(DOSSIER, nom)
    with open(chemin, 'wb') as f:
        f.write(struct.pack(fmt, H))
        f.write(struct.pack(fmt, W))
        if motif is None:
            f.write(bytes(nb_pixels))
        else:
            f.write(bytes(motif(i) for i in range(nb_pixels)))
    print(f"  {nom:<18} {os.path.getsize(chemin):>6} octets")

def cadre(W, H):
    """Pixels noirs sur le bord, blancs ailleurs (imite un bord de case)."""
    def f(i):
        l, c = divmod(i, W)
        return 1 if (l < 2 or l >= H-2 or c < 2 or c >= W-2) else 0
    return f

# bitmaps de FontRasterized_0_1.h (moodle), pour dessiner de vrais chiffres
CHIFFRES = {
    0: [0x0, 0x0, 0xFF0000, 0x3FFC000, 0x7FFE000, 0xFFFE000, 0xFFFF000, 0x1FC3F000,
        0x1F83F000, 0x1F81F800, 0x3F01F800, 0x3F01F800, 0x3F01F800, 0x3F01F800, 0x3F01F800, 0x3F01F800,
        0x3F01F800, 0x3F01F800, 0x3F01F800, 0x3F01F800, 0x3F01F800, 0x3F01F800, 0x1F81F800, 0x1F81F800,
        0x1FC3F000, 0xFE7F000, 0xFFFF000, 0x7FFE000, 0x7FFC000, 0x1FF8000, 0x3C0000, 0x0],
    1: [0x0, 0x0, 0x1F0000, 0x1F0000, 0x3F0000, 0x7F0000, 0x1FF0000, 0x1FFF0000,
        0x1FFF0000, 0x1FFF0000, 0xFFF0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000,
        0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000,
        0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x3F0000, 0x0, 0x0],
}

def chiffre(d, W, x, y):
    """Case blanche de largeur W avec le chiffre d, coin haut-gauche en (x, y)."""
    def f(i):
        l, c = divmod(i, W)
        r, k = l - y, c - x
        return 1 if 0 <= r < 32 and 0 <= k < 32 and (CHIFFRES[d][r] >> (31 - k)) & 1 else 0
    return f

print("Generation des fichiers de test :")

# --- cas valides -------------------------------------------------
gen('t_ok.bin',        75, 75, 75*75, motif=cadre(75, 75))
gen('t_nonsquare.bin', 75, 71, 75*71)
gen('t_min50.bin',     50, 50, 50*50)
gen('t_max1000.bin', 1000,1000, 1000*1000)

# --- reconnaissance des chiffres (etape 3) -----------------------
gen('t_chiffre0.bin',    75, 75, 75*75, motif=chiffre(0, 75, 21, 21))
gen('t_chiffre1.bin',    75, 75, 75*75, motif=chiffre(1, 75, 21, 21))
gen('t_chiffre0_50.bin', 50, 50, 50*50, motif=chiffre(0, 50, 0, 0))    # premiere position
gen('t_chiffre1_50.bin', 50, 50, 50*50, motif=chiffre(1, 50, 18, 18))  # derniere position
gen('t_chiffre0_bas.bin', 75, 71, 75*71, motif=chiffre(0, 75, 43, 39)) # derniere position, non carree
# entete hauteur, largeur (slides rev. 4) comme Cell0_rect.bin et Cell1_rect.bin (moodle)
gen('t_hl0.bin',         67, 58, 58*67, motif=chiffre(0, 67, 23, 17))
gen('t_hl1.bin',         68, 62, 62*68, motif=chiffre(1, 68, 25, 18))
gen('t_hl1_74.bin',      75, 74, 74*75, motif=chiffre(1, 75, 20, 18))  # 1 px d'ecart seulement
gen('t_lh0_74.bin',      74, 75, 75*74, motif=chiffre(0, 75, 20, 18))  # ancien ordre largeur, hauteur
gen('t_noir.bin',        75, 75, 75*75, motif=lambda i: 1)
gen('t_chiffre0_200.bin', 200, 200, 200*200, motif=chiffre(0, 200, 90, 90))  # grande case, 98.6% blanche

def deux(i):
    """un '0' parfait a gauche et un '1' a droite, case de 100 x 60"""
    return chiffre(0, 100, 5, 14)(i) or chiffre(1, 100, 60, 14)(i)
gen('t_deux.bin',       100, 60, 100*60, motif=deux)                         # egalite parfaite
gen('t_deux_1abime.bin', 100, 60, 100*60,                                    # le '1' a des pixels faux
    motif=lambda i: 0 if 60 <= i % 100 < 92 and i // 100 in (40, 41) else deux(i))

def smiley(i):
    """cercle, deux yeux et une bouche : ni 0, ni 1, ni vide"""
    l, c = divmod(i, 75)
    y, x = l - 37, c - 37
    r = (x*x + y*y) ** 0.5
    return 1 if 22 <= r <= 27 or (8 <= r <= 14 and y > 4) or (abs(abs(x) - 9) <= 3 and abs(y + 9) <= 3) else 0
gen('t_smiley.bin',      75, 75, 75*75, motif=smiley)

# --- dimensions hors bornes -------------------------------------
gen('t_zero.bin',       0, 75, 0)
gen('t_49.bin',        49, 75, 49*75)
gen('t_h49.bin',       75, 49, 75*49)
gen('t_1001.bin',    1001, 75, 1001*75)
gen('t_h1001.bin',     75, 1001, 75*1001)
gen('t_neg100.bin', 4294967196, 75, 100)

# --- incoherence taille / entete --------------------------------
gen('t_manque.bin',    75, 75, 5000)
gen('t_manque1.bin',   75, 75, 75*75 - 1)
gen('t_trop.bin',      75, 75, 6000)
gen('t_trop0.bin',     75, 75, 75*75 + 1, motif=lambda i: chiffre(0, 75, 21, 21)(i) if i < 75*75 else 7)
gen('t_entete.bin',    75, 75, 0)

# --- valeur de pixel invalide (un pixel = 2) ---------------------
gen('t_pixel2.bin',    75, 75, 75*75, motif=lambda i: 2 if i == 100 else 0)

# --- endianness --------------------------------------------------
gen('t_swap.bin',      75, 75, 75*75, swap=True)

# --- entetes cassees ---------------------------------------------
open(os.path.join(DOSSIER, 't_vide.bin'), 'wb').close()
print(f"  {'t_vide.bin':<18} {0:>6} octets")

with open(os.path.join(DOSSIER, 't_tronq.bin'), 'wb') as f:
    f.write(b'\x4b\x00\x00\x00\x4b\x00')      # H complet, W tronque
print(f"  {'t_tronq.bin':<18} {6:>6} octets")

print("\nTaille attendue pour 75x75 :", 8 + 75*75, "octets")
