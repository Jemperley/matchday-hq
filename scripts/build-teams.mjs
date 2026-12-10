// One-time (re-runnable) script: builds teams.json from ESPN's public team lists.
// It saves each team's ID, name, abbreviation, league and colours. It does not download logos:
// those belong to the teams and leagues, so the site draws its own original badges in each team's colours.
// Run with:  node scripts/build-teams.mjs   (Node 18+)
import { writeFile } from 'node:fs/promises';

const LEAGUES = [
  ['nfl', 'football/nfl', 'NFL'],
  ['mlb', 'baseball/mlb', 'MLB'],
  ['nba', 'basketball/nba', 'NBA'],
  ['nhl', 'hockey/nhl', 'NHL'],
  ['cfb', 'football/college-football', 'College Football'],
  ['cbb', 'basketball/mens-college-basketball', "Men's College Basketball"],
  ['eng.1', 'soccer/eng.1', 'Premier League'],
  ['esp.1', 'soccer/esp.1', 'La Liga'],
  ['ger.1', 'soccer/ger.1', 'Bundesliga'],
  ['ita.1', 'soccer/ita.1', 'Serie A'],
  ['fra.1', 'soccer/fra.1', 'Ligue 1'],
  ['usa.1', 'soccer/usa.1', 'MLS'],
];
const hex = v => (/^[0-9a-f]{6}$/i.test(v || '') ? v.toLowerCase() : null);

const out = { built: new Date().toISOString(), source: 'ESPN public team lists (site.api.espn.com)', leagues: {} };
let total = 0;
for (const [key, path, name] of LEAGUES) {
  const url = `https://site.api.espn.com/apis/site/v2/sports/${path}/teams?limit=1000`;
  const res = await fetch(url);
  if (!res.ok) { console.error(`${name}: HTTP ${res.status}, skipped`); continue; }
  const j = await res.json();
  const teams = (j.sports?.[0]?.leagues?.[0]?.teams || []).map(x => x.team).filter(Boolean);
  const map = {};
  for (const t of teams) {
    map[t.id] = {
      name: t.displayName,
      short: t.shortDisplayName || t.name || t.displayName,
      abbr: t.abbreviation || '',
      league: key,
      color: hex(t.color),
      alt: hex(t.alternateColor),
    };
  }
  out.leagues[key] = { name, path, teams: map };
  total += teams.length;
  console.log(`${name}: ${teams.length} teams`);
}
await writeFile(new URL('../teams.json', import.meta.url), JSON.stringify(out));
console.log(`Saved teams.json with ${total} teams.`);
