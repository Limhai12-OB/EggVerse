"""16 — Clickable HTML prototype for flows A–E (stand-in for Figma prototyping while Figma is unavailable).

Writes design/prototype/index.html. Uses the PNG previews and the hotspot registry from screens.py.
Open the file directly in a browser; no server, no network.
"""

from __future__ import annotations

import json
import os

from ev import ROOT

FLOWS = {
    "A": ("HUD → Inventory → Details → Equip", ["hud-established", "creature-inventory", "creature-details", "creature-details-equipped"]),
    "B": ("Egg collection → Hatchery → Confirm → Reveal", ["hud-new-player", "hatchery-panel", "hatch-confirm", "hatch-reveal", "creature-details-equipped"]),
    "C": ("Inventory → Customization → Preview → Equip", ["creature-inventory", "creature-details", "customization", "customization-preview", "customization-equipped"]),
    "D": ("World Map → Region Details → Objective", ["world-map", "world-map-region", "hud-exploration"]),
    "E": ("Index → Species Details → Collection Progress", ["collection-index", "species-details", "collection-progress"]),
}

HTML = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>EggVerse — clickable prototype (flows A–E)</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
@font-face{font-family:Fredoka;src:url(../fonts/Fredoka-Variable.ttf)}
@font-face{font-family:Nunito;src:url(../fonts/Nunito-Variable.ttf)}
:root{--ink:#293D35;--cream:#FFF3DC;--paper:#FFFDF7;--forest:#2F7A4B;--amber:#F6C453}
*{box-sizing:border-box}body{margin:0;background:var(--ink);color:var(--paper);font:700 16px Nunito,system-ui,sans-serif}
header{display:flex;flex-wrap:wrap;gap:8px;align-items:center;padding:12px 16px}
h1{font:600 22px Fredoka,sans-serif;margin:0 16px 0 0}
button{font:800 15px Nunito,sans-serif;border:2px solid var(--ink);border-radius:999px;padding:8px 14px;background:var(--cream);color:var(--ink);cursor:pointer;min-height:44px}
button[aria-pressed=true]{background:var(--amber)}button:focus-visible{outline:3px solid var(--amber);outline-offset:2px}
#stage{position:relative;margin:0 auto;max-width:min(100vw,calc((100vh - 150px)*16/9));aspect-ratio:16/9}
#stage img{width:100%;height:100%;display:block;border-radius:8px}
.hot{position:absolute;border:3px dashed transparent;border-radius:14px;background:none;padding:0;min-height:0}
.hot:hover,.hot:focus-visible,body.show .hot{border-color:var(--amber);background:rgba(246,196,83,.18)}
footer{display:flex;gap:8px;align-items:center;justify-content:center;padding:10px}
#crumb{min-width:320px;text-align:center}
small{opacity:.8}
</style></head><body>
<header><h1>EggVerse prototype</h1><span id="flows"></span>
<button id="hint" aria-pressed="false" title="Show clickable areas (H)">Show hotspots</button>
<small>Concept screens — not the live game. Arrow keys / buttons step through a flow.</small></header>
<div id="stage"><img id="shot" alt=""></div>
<footer><button id="prev">◂ Back</button><span id="crumb"></span><button id="next">Next ▸</button></footer>
<script>
const FLOWS=__FLOWS__;const HOT=__HOT__;const W=1920,H=1080;
let flow="A",i=0;
const $=id=>document.getElementById(id);
function render(){const seq=FLOWS[flow][1],name=seq[i];$("shot").src="../previews/screens__"+name+".png";$("shot").alt=name;
document.querySelectorAll(".hot").forEach(e=>e.remove());
(HOT[name]||[]).forEach(h=>{const b=document.createElement("button");b.className="hot";b.title=h.label;b.setAttribute("aria-label",h.label);
Object.assign(b.style,{left:h.x/W*100+"%",top:h.y/H*100+"%",width:h.w/W*100+"%",height:h.h/H*100+"%"});
b.onclick=()=>{const j=seq.indexOf(h.to);if(j>=0){i=j}else{const k=Object.keys(FLOWS).find(f=>FLOWS[f][1].includes(h.to));flow=k;i=FLOWS[k][1].indexOf(h.to)}render()};$("stage").appendChild(b)});
$("crumb").textContent="Flow "+flow+" · "+FLOWS[flow][0]+" · "+(i+1)+"/"+seq.length+" ("+name+")";
document.querySelectorAll("#flows button").forEach(b=>b.setAttribute("aria-pressed",b.dataset.f===flow));}
Object.keys(FLOWS).forEach(f=>{const b=document.createElement("button");b.textContent=f;b.dataset.f=f;b.title=FLOWS[f][0];b.onclick=()=>{flow=f;i=0;render()};$("flows").appendChild(b)});
$("prev").onclick=()=>{i=Math.max(0,i-1);render()};$("next").onclick=()=>{i=Math.min(FLOWS[flow][1].length-1,i+1);render()};
$("hint").onclick=()=>{const on=document.body.classList.toggle("show");$("hint").setAttribute("aria-pressed",on)};
addEventListener("keydown",e=>{if(e.key==="ArrowRight")$("next").click();if(e.key==="ArrowLeft")$("prev").click();if(e.key==="h"||e.key==="H")$("hint").click()});
render();
</script></body></html>
"""


def build():
    with open(os.path.join(ROOT, "prototype", "hotspots.json"), encoding="utf-8") as fh:
        hot = json.load(fh)
    out = os.path.join(ROOT, "prototype", "index.html")
    with open(out, "w", encoding="utf-8") as fh:
        fh.write(HTML.replace("__FLOWS__", json.dumps(FLOWS)).replace("__HOT__", json.dumps(hot)))
    return []  # no SVG to render
