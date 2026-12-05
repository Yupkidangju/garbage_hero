"""고물용사의 동일한 황동 각인 문양을 SVG로 생성한다. 외부 이미지/폰트는 쓰지 않는다."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "game/assets/ui/glyphs"
SHAPES = {
    "potion": '<path d="M18 5h12v8H18z" fill="#76613b"/><path d="M20 13v7c0 3-3 5-6 8a10 10 0 0 0 7 16h6a10 10 0 0 0 7-16c-3-3-6-5-6-8v-7z" fill="#304947"/><path d="M13 31q6 3 11 1t11 0q2 9-8 12h-6q-11-3-8-13z" fill="#974547"/><path d="M24 28v10m-5-5h10"/>',
    "inventory": '<path d="M12 15V11q0-4 4-4h16q4 0 4 4v4M20 8V4h8v4"/><rect x="7" y="15" width="34" height="27" rx="4" fill="#304947"/><path d="M7 25h34M20 22h8v8h-8zM13 34h5m12 0h5"/>',
    "skills": '<path d="M24 30V20M10 20h28M10 20v-7m28 7v-7"/><path d="m24 29 8 8-8 8-8-8z" fill="#76613b"/><path d="m10 3 7 7-7 7-7-7zm28 0 7 7-7 7-7-7z" fill="#304947"/><path d="m24 10 4 4-4 4-4-4z"/>',
    "map": '<path d="m4 10 13-5 14 5 13-5v33l-13 5-14-5-13 5z" fill="#304947"/><path d="M17 5v33m14-28v33M10 21l8 5 13-9 7 8" stroke-dasharray="3 4"/><path d="m30 15 4-3 4 3-4 6z" fill="#e9bb6b"/>',
    "settings": '<path d="m20 4 8 0 2 7 6 3 7-1 4 7-5 5v6l3 5-6 6-7-3-5 2-3 5-8-2-1-7-5-3-7 1-3-8 6-5 1-5-4-6 6-6 6 3z" fill="#304947"/><circle cx="24" cy="25" r="8"/><circle cx="24" cy="25" r="3" fill="#e9bb6b"/>',
    "pause": '<rect x="9" y="8" width="10" height="32" rx="2" fill="#76613b"/><rect x="29" y="8" width="10" height="32" rx="2" fill="#76613b"/>',
    "chest": '<path d="M5 21q0-13 13-13h12q13 0 13 13v19H5z" fill="#304947"/><path d="M5 23h38M15 9v31m18-31v31"/><rect x="20" y="20" width="8" height="11" rx="1" fill="#76613b"/>',
    "shop": '<path d="M6 19 11 6h26l5 13q-3 6-8 1-5 5-10 0-5 5-10 0-5 5-8-1z" fill="#76613b"/><path d="M9 24v18h30V24M19 42V29h10v13M18 7l-2 13m14-13 2 13"/>',
    "traveler": '<path d="M9 21 17 9h15l7 12v13H9z" fill="#304947"/><path d="M5 34h38M16 9l3-5h11l3 5M15 23h18M39 31l6-4"/><circle cx="15" cy="39" r="5" fill="#76613b"/><circle cx="35" cy="39" r="5" fill="#76613b"/>',
    "coach": '<path d="M5 15h33v19H9z" fill="#304947"/><path d="M9 15 14 7h18l5 8M15 20h14m-14 6h14M38 31l8-6"/><circle cx="15" cy="39" r="5" fill="#76613b"/><circle cx="34" cy="39" r="5" fill="#76613b"/>',
    "elder": '<path d="M10 6h27v29l-13 9-14-9z" fill="#304947"/><path d="M17 14h13m-13 7h13m-13 7h7M24 35l3 3 6-7"/>',
    "sword": '<path d="M18 29 32 7l10-3-1 11-21 17z" fill="#51645b"/><path d="m11 25 15 12M6 40l10-11 5 5-10 11z" fill="#76613b"/>',
    "bow": '<path d="M10 4q35 20 0 40M10 4l12 20-12 20M4 24h37m-8-7 8 7-8 7"/><path d="m6 19 6 5-6 5" fill="#76613b"/>',
    "staff": '<path d="M8 43 29 18M26 21l-5-8 2-8 9-3 9 6-2 9-10 5z" fill="#304947"/><path d="m29 8 7 3-2 6-7-3z" fill="#e9bb6b"/><path d="m11 32 5 4m-9 1 5 4"/>',
    "spear": '<path d="M7 43 31 19M29 21l-2-7L42 3l-4 19-7 3z" fill="#51645b"/><path d="m24 21 9 9m-24 6 4 4"/>',
    "mace": '<path d="M8 42 25 24M20 26l-3-10 8-9 12 1 7 10-8 11-12 1z" fill="#51645b"/><path d="m25 7 3 11 9-10M17 16l11 2 8 11M5 39l4 5m2-12 5 5"/>',
    "armor": '<path d="M16 5q8 8 16 0l11 8-6 10-5-3v23H16V20l-5 3-6-10z" fill="#304947"/><path d="M16 16h16M24 11v29M16 28h16M16 36h16"/>',
    "shield": '<path d="M24 4 42 11l-3 19q-4 9-15 15Q13 39 9 30L6 11z" fill="#304947"/><path d="m24 11 11 5-2 12q-2 5-9 9-7-4-9-9l-2-12z"/><path d="M24 13v20m-8-10h16"/>',
    "boots": '<path d="M12 5h19v22l11 8v8H7v-9l5-9z" fill="#304947"/><path d="M13 12h17M14 20h10m-10 6h10M8 36h32M8 43h34"/>',
    "helmet": '<path d="M9 24q0-18 15-18t15 18v15l-10 4V27H19v16l-10-4z" fill="#304947"/><path d="M24 6v18M10 20h28M5 24h38M15 10l-4-6m22 6 4-6"/>',
    "ring": '<path d="m18 5 12 0 6 7-12 10-12-10z" fill="#76613b"/><path d="m18 5 6 17 6-17M15 22q-8 1-8 10 0 11 17 11t17-11q0-9-8-10M14 28q-3 9 10 9t10-9"/>',
    "necklace": '<path d="M8 5q0 19 16 26Q40 24 40 5M14 4q0 18 10 22Q34 22 34 4"/><path d="m24 26 10 10-10 10-10-10z" fill="#76613b"/><path d="m24 32 4 4-4 4-4-4z"/>',
    "all": '<rect x="5" y="5" width="15" height="15" rx="2" fill="#304947"/><rect x="28" y="5" width="15" height="15" rx="2"/><rect x="5" y="28" width="15" height="15" rx="2"/><rect x="28" y="28" width="15" height="15" rx="2" fill="#76613b"/>',
    "coin": '<circle cx="24" cy="24" r="19" fill="#76613b"/><circle cx="24" cy="24" r="13"/><path d="M29 16h-8l-4 4 14 8-4 4h-8m5-19v22"/>',
    "heart": '<path d="M24 42 6 25Q-1 12 10 7q8-4 14 6 6-10 14-6 11 5 4 18z" fill="#754d45"/><path d="M8 24h10l4-7 5 13 4-6h9"/>',
    "critical": '<path d="m26 3-8 16H7l13 9-3 17 10-17h14l-13-9z" fill="#76613b"/>',
    "strength": '<path d="m9 36 4-18 7-7 8 4-2 8h-8l6 6h10l4-7 5 4-2 13-12 5-14-1z" fill="#76613b"/><path d="M13 18l8 3m3 8-1 8"/>',
    "agility": '<path d="m8 28 16-21 16 21M13 39l11-15 11 15M18 28h12"/>',
    "skill_point": '<path d="m24 3 6 14 15 7-15 6-6 15-7-15L3 24l14-7z" fill="#76613b"/><path d="m24 15 3 6 6 3-6 3-3 6-3-6-6-3 6-3z"/>',
    "experience": '<path d="m24 3 6 12 14 3-10 10 2 16-12-7-13 7 3-16L3 18l15-3z" fill="#304947"/>',
    "close": '<path d="M12 12l24 24M36 12 12 36"/>',
    "back": '<path d="M24 9 9 24l15 15M10 24h31"/>',
    "forward": '<path d="m24 9 15 15-15 15M38 24H7"/>',
    "play": '<path d="m16 7 25 17-25 17z" fill="#76613b"/>',
    "quit": '<path d="M27 6H8v36h19M20 24h23M35 16l8 8-8 8"/><circle cx="15" cy="24" r="1"/>',
    "lock": '<path d="M14 20v-8q0-10 10-10t10 10v8"/><rect x="9" y="20" width="30" height="24" rx="3" fill="#304947"/><circle cx="24" cy="30" r="3"/><path d="M24 33v5"/>',
    "unlock": '<path d="M16 20v-8q0-10 10-10t10 10"/><rect x="9" y="20" width="30" height="24" rx="3" fill="#304947"/><circle cx="24" cy="30" r="3"/><path d="M24 33v5"/>',
    "equip": '<path d="m6 24 11 12L42 9"/><path d="M6 7h17M6 7v12M42 41H25m17 0V29"/>',
    "merge": '<path d="m24 3 6 9-6 9-6-9zm-15 24 6 9-6 9-6-9zm30 0 6 9-6 9-6-9z" fill="#304947"/><path d="m13 26 8-8m6 0 8 8M18 36h12m-9-5 5 5-5 5"/>',
    "upgrade": '<path d="M9 43h30M15 36V23H6L24 5l18 18h-9v13z" fill="#76613b"/>',
    "buy": '<path d="M3 7h7l5 25h24l5-18H12M17 23h22"/><circle cx="19" cy="40" r="3"/><circle cx="35" cy="40" r="3"/><path d="M25 3v15m-6-6 6 6 6-6"/>',
    "sell": '<path d="M7 15h34v27H7z" fill="#304947"/><path d="M15 23h18M24 28V3m-7 7 7-7 7 7M13 35h5m12 0h5"/>',
    "store": '<path d="M5 21h13m12 0h13v22H5z" fill="#304947"/><path d="M24 3v27m-8-8 8 8 8-8M13 36h22"/>',
    "withdraw": '<path d="M5 21h13m12 0h13v22H5z" fill="#304947"/><path d="M24 30V3m-8 8 8-8 8 8M13 36h22"/>',
    "check": '<circle cx="24" cy="24" r="19" fill="#304947"/><path d="m13 24 8 8 15-17"/>',
    "ongoing": '<circle cx="24" cy="24" r="18"/><path d="M24 10v15l10 5"/>',
    "search": '<circle cx="20" cy="20" r="13" fill="#304947"/><path d="m30 30 13 13M12 20h16m-8-8v16"/>',
    "filter": '<path d="M5 7h38L29 23v17l-10 4V23z" fill="#304947"/>',
    "keyboard": '<rect x="3" y="10" width="42" height="29" rx="3" fill="#304947"/><path d="M10 17h3m5 0h3m5 0h3m5 0h4M10 24h3m5 0h3m5 0h3m5 0h4M12 32h24"/>',
    "screen": '<rect x="4" y="5" width="40" height="29" rx="3" fill="#304947"/><path d="M24 34v9m-9 0h18M10 27h28"/>',
    "controls": '<path d="M10 13h28l7 20q2 11-8 5l-6-5H17l-6 5Q1 44 3 33z" fill="#304947"/><path d="M14 19v11m-5-5h10M32 20h1m4 6h1"/>',
    "plus": '<path d="M24 7v34M7 24h34"/>',
}

SHAPES["search_field"] = SHAPES["search"]

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, shape in SHAPES.items():
        size = 20 if name == "search_field" else 64
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 48 48"><g fill="none" stroke="#f1d29c" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">{shape}</g></svg>\n'
        (OUT / f"{name}.svg").write_text(svg, encoding="utf-8")
    print(f"Created {len(SHAPES)} original brass glyphs in {OUT}")
