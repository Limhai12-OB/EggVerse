"""Painted albedo atlases by UV rasterisation (runs inside Blender or plain Python with numpy).

Production assets carry a real UV layout and one hand-designed albedo texture instead of the flat
palette atlas (materials.py). A generator describes every triangle with its three UVs and three
"feature" vectors (object-space position + free parameters such as leaf s/t or eye-plane x/z) and
a part id. `rasterize` interpolates the features to every covered texel, the generator turns them
into colours per part (pure numpy), and `finish` pads the islands (edge dilation, so mip-maps
never pick up the background) and box-filters the supersampled image down to the target size.
Colour maths happens in sRGB, matching how the hex palette is specified.
"""

from __future__ import annotations

import numpy as np


def hex_rgb(hex_str: str) -> np.ndarray:
    h = hex_str.lstrip("#")
    return np.array([int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)], dtype=np.float32)


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    """Blend colour arrays/constants a -> b by t (broadcasts a trailing colour axis)."""
    t = np.asarray(t, dtype=np.float32)[..., None]
    return a * (1 - t) + b * t


def rasterize(size: int, uv: np.ndarray, feat: np.ndarray, part: np.ndarray):
    """uv (N,3,2) in 0..1, feat (N,3,F), part (N,) -> (features (size,size,F), part ids, coverage).

    Row 0 is v = 0 (Blender image pixel order). Texel centres are sampled; triangles with no
    UV area (e.g. collapsed pole corners) are skipped and later covered by dilation.
    """
    n_feat = feat.shape[2]
    out = np.zeros((size, size, n_feat), dtype=np.float32)
    pid = np.full((size, size), -1, dtype=np.int16)
    pts = uv.astype(np.float64) * size
    for k in range(len(pts)):
        a, b, c = pts[k]
        x0 = max(int(np.floor(min(a[0], b[0], c[0]))), 0)
        x1 = min(int(np.ceil(max(a[0], b[0], c[0]))), size - 1)
        y0 = max(int(np.floor(min(a[1], b[1], c[1]))), 0)
        y1 = min(int(np.ceil(max(a[1], b[1], c[1]))), size - 1)
        if x1 < x0 or y1 < y0:
            continue
        e1, e2 = b - a, c - a
        den = e1[0] * e2[1] - e2[0] * e1[1]
        if abs(den) < 1e-12:
            continue
        xs = np.arange(x0, x1 + 1) + 0.5
        ys = np.arange(y0, y1 + 1) + 0.5
        X, Y = np.meshgrid(xs, ys)
        px, py = X - a[0], Y - a[1]
        l1 = (px * e2[1] - e2[0] * py) / den
        l2 = (e1[0] * py - px * e1[1]) / den
        l0 = 1 - l1 - l2
        inside = (l0 >= -1e-6) & (l1 >= -1e-6) & (l2 >= -1e-6)
        if not inside.any():
            continue
        f = l0[inside][:, None] * feat[k, 0] + l1[inside][:, None] * feat[k, 1] + l2[inside][:, None] * feat[k, 2]
        iy = Y[inside].astype(np.int64)
        ix = X[inside].astype(np.int64)
        out[iy, ix] = f
        pid[iy, ix] = part[k]
    return out, pid, pid >= 0


def dilate(img: np.ndarray, covered: np.ndarray, passes: int) -> tuple[np.ndarray, np.ndarray]:
    """Grow island colours outward `passes` texels (mean of covered 8-neighbours)."""
    img = img.copy()
    cov = covered.copy()
    for _ in range(passes):
        acc = np.zeros_like(img)
        cnt = np.zeros(cov.shape, dtype=np.float32)
        pad_i = np.pad(img, ((1, 1), (1, 1), (0, 0)))
        pad_c = np.pad(cov, 1).astype(np.float32)
        h, w = cov.shape
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dy == 0 and dx == 0:
                    continue
                c = pad_c[1 + dy : 1 + dy + h, 1 + dx : 1 + dx + w]
                acc += pad_i[1 + dy : 1 + dy + h, 1 + dx : 1 + dx + w] * c[..., None]
                cnt += c
        grow = (~cov) & (cnt > 0)
        if not grow.any():
            break
        img[grow] = acc[grow] / cnt[grow][:, None]
        cov = cov | grow
    return img, cov


def finish(img: np.ndarray, covered: np.ndarray, factor: int, passes: int, fill) -> np.ndarray:
    """Dilate islands, fill the rest with `fill`, then box-downsample by `factor` -> RGBA float."""
    img, cov = dilate(img, covered, passes)
    img[~cov] = fill
    if factor > 1:
        h, w, ch = img.shape
        img = img.reshape(h // factor, factor, w // factor, factor, ch).mean(axis=(1, 3))
    rgba = np.ones((img.shape[0], img.shape[1], 4), dtype=np.float32)
    rgba[..., :3] = np.clip(img, 0, 1)
    return rgba


def polyline_distance(px: np.ndarray, py: np.ndarray, pts: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Distance from points to a polyline (M,2) and the arc parameter (0..1) of the closest point."""
    best = np.full(px.shape, np.inf, dtype=np.float64)
    arc = np.zeros(px.shape, dtype=np.float64)
    seg_len = np.linalg.norm(np.diff(pts, axis=0), axis=1)
    cum = np.concatenate([[0.0], np.cumsum(seg_len)])
    total = cum[-1] if cum[-1] > 0 else 1.0
    for i in range(len(pts) - 1):
        a, b = pts[i], pts[i + 1]
        d = b - a
        L2 = max(float(d @ d), 1e-12)
        t = np.clip(((px - a[0]) * d[0] + (py - a[1]) * d[1]) / L2, 0, 1)
        qx, qy = a[0] + t * d[0], a[1] + t * d[1]
        dist = np.hypot(px - qx, py - qy)
        closer = dist < best
        best = np.where(closer, dist, best)
        arc = np.where(closer, (cum[i] + t * seg_len[i]) / total, arc)
    return best, arc
