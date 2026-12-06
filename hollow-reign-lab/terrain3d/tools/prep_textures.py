"""Builds the Terrain3D texture inputs (albedo+height-in-alpha, normal+roughness-in-alpha, 512x512 PNG) from textures
the game already owns. Run: python3 -B tools/prep_textures.py <path-to-hollow-reign>"""
import sys
from PIL import Image
import numpy as np
root = sys.argv[1] if len(sys.argv) > 1 else "../../hollow-reign"
A = root + "/assets/"
# name: (albedo, normal, rough default, tint)
LAYERS = {
    "turf":  ("textures/floor_blackwood.jpg", "textures/floor_blackwood_n.png", 0.85, (1.15, 1.9, 0.75)),   # the game tints this dark leaf-litter green in its shader
    "scree": ("textures/floor_roost.jpg", "textures/floor_roost_n.png", 0.9, (1.7, 1.55, 1.4)),
    "rock":  ("textures/floor_deep.jpg", "textures/floor_deep_n.png", 0.8, (0.85, 0.82, 0.8), 0.75),   # desaturated: the game greys this purple stone
    "sand":  ("textures/floor_sanctuary.jpg", "textures/floor_sanctuary_n.png", 0.95, (1.45, 1.38, 1.1)),  # stand-in: no sand texture in the repo
    "road":  ("world/kit/tex/kit_pave_albedo_1k.jpg", "world/kit/tex/kit_pave_normal_1k.jpg", 0.9, (1.0, 1.0, 1.0)),
}
for name, spec in LAYERS.items():
    a, n, rough, tint = spec[:4]
    desat = spec[4] if len(spec) > 4 else 0.0
    alb = np.asarray(Image.open(A + a).convert("RGB").resize((512, 512), Image.LANCZOS), dtype=np.float32) / 255.0
    nrm = Image.open(A + n).convert("RGB").resize((512, 512), Image.LANCZOS)
    lum = alb @ np.array([0.3, 0.59, 0.11], dtype=np.float32)
    height = np.clip((lum - lum.mean()) * 1.6 + 0.5, 0, 1)
    alb = alb * (1 - desat) + (alb @ np.array([0.3, 0.59, 0.11], dtype=np.float32))[..., None] * desat
    alb = np.clip(alb * np.array(tint, dtype=np.float32), 0, 1)
    out = np.dstack([alb, height])
    Image.fromarray((out * 255).astype(np.uint8), "RGBA").save(f"tex/{name}_a.png", optimize=True)
    nn = np.asarray(nrm, dtype=np.float32) / 255.0
    out = np.dstack([nn, np.full(nn.shape[:2], rough, dtype=np.float32)])
    Image.fromarray((out * 255).astype(np.uint8), "RGBA").save(f"tex/{name}_n.png", optimize=True)
print("ok")
