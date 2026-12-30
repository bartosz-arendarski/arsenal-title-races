"""Draw docs/title_race.svg from fct_title_race. Run after dbt build."""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
SEASONS = {"2022-23": "#f47230", "2025-26": "#257de0"}
WIDTH, HEIGHT = 860, 440
LEFT, RIGHT, TOP, BOTTOM = 56, 730, 88, 384
Y_MIN, Y_MAX, GAMES = -10, 10, 38
INK, MUTED, GRID, AXIS = "#191919", "#666666", "#e7e7e7", "#c2c2c2"


def x(game):
    return LEFT + (game - 1) * (RIGHT - LEFT) / (GAMES - 1)


def y(gap):
    return BOTTOM - (gap - Y_MIN) * (BOTTOM - TOP) / (Y_MAX - Y_MIN)


def text(px, py, words, size=13, fill=MUTED, anchor="start", weight=400):
    return (
        f'<text x="{px:.1f}" y="{py:.1f}" font-size="{size}" fill="{fill}" '
        f'text-anchor="{anchor}" font-weight="{weight}">{words}</text>'
    )


def load():
    with duckdb.connect(str(ROOT / "arsenal.duckdb"), read_only=True) as db:
        rows = db.execute(
            "select season, points_gap from fct_title_race "
            "where team = 'Arsenal' and season in (?, ?) order by season, game_number",
            list(SEASONS),
        ).fetchall()
    gaps = {season: [int(gap) for s, gap in rows if s == season] for season in SEASONS}
    for season, values in gaps.items():
        if len(values) != GAMES:
            raise SystemExit(f"{season} has {len(values)} games, expected {GAMES}")
    return gaps


def draw(gaps):
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDTH} {HEIGHT}" role="img" '
        'aria-labelledby="title desc" font-family="system-ui, -apple-system, \'Segoe UI\', sans-serif">',
        '<title id="title">Arsenal\'s points gap after each game, 2022-23 and 2025-26</title>',
        '<desc id="desc">'
        + " ".join(f"{s}: biggest lead {max(v)}, final gap {v[-1]:+d}." for s, v in gaps.items())
        + "</desc>",
        f'<rect width="{WIDTH}" height="{HEIGHT}" fill="#ffffff"/>',
        text(LEFT, 32, "Two late slips, two different endings", 19, INK, weight=600),
        text(LEFT, 54, "Arsenal's points ahead of the next club when top, or behind first place when not"),
    ]
    for gap in range(Y_MIN, Y_MAX + 1, 5):
        parts.append(
            f'<line x1="{LEFT}" x2="{RIGHT}" y1="{y(gap):.1f}" y2="{y(gap):.1f}" '
            f'stroke="{AXIS if gap == 0 else GRID}"/>'
        )
        parts.append(text(LEFT - 10, y(gap) + 4, f"{gap:+d}" if gap else "0", anchor="end"))
    for game in (1, 10, 20, 30, 38):
        parts.append(text(x(game), BOTTOM + 22, game, anchor="middle"))
    parts.append(text((LEFT + RIGHT) / 2, BOTTOM + 44, "Games played", anchor="middle"))
    for season, colour in SEASONS.items():
        values = gaps[season]
        points = " ".join(f"{x(i):.1f},{y(gap):.1f}" for i, gap in enumerate(values, 1))
        parts.append(
            f'<polyline points="{points}" fill="none" stroke="{colour}" stroke-width="2" '
            'stroke-linejoin="round" stroke-linecap="round"/>'
        )
        end = values[-1]
        parts.append(
            f'<circle cx="{x(GAMES):.1f}" cy="{y(end):.1f}" r="5" fill="{colour}" '
            'stroke="#ffffff" stroke-width="2"/>'
        )
        result = "champions" if end > 0 else "2nd"
        parts.append(text(RIGHT + 14, y(end) - 2, season, 14, INK, weight=600))
        parts.append(text(RIGHT + 14, y(end) + 15, f"{end:+d}, {result}"))
    return "\n".join(parts + ["</svg>", ""])


if __name__ == "__main__":
    target = ROOT / "docs" / "title_race.svg"
    target.write_text(draw(load()))
    print(f"Wrote {target.relative_to(ROOT)}")
