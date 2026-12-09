# Matchday HQ

A personal football hub for the Premier League, La Liga, Bundesliga, Serie A, Ligue 1 and the Champions League: scores, standings, club pages with stats, news, and a Bet Center with model odds, props, parlays and a free score-picks game.

## How it works

- `index.html` is the whole app (HTML, CSS and JavaScript in one file).
- `data.json` holds all the football data: results, fixtures, standings, players, lineups, news and the curated club pages. The page loads it on every visit.
- A scheduled Claude task refreshes `data.json` and commits it to this repository (hourly on match days), so the site updates without redeploying anything.
- `manifest.webmanifest`, `sw.js` and `icons/` make it installable as an app ("Add to Home Screen" on iPhone, "Install app" on Android and desktop Chrome).
- Picks, slips, parlays and team choices are saved in each visitor's own browser.

Odds on the site are the site's own estimates from a goals model, not sportsbook prices. For fun only: if you bet for real you must be 21+ where it's legal; help is available at 1-800-GAMBLER.

Club badges are original designs in each club's colours, not official crests.
