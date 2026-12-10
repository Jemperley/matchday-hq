# Matchday HQ

A personal sports hub. Soccer covers the Premier League, La Liga, Bundesliga, Serie A, Ligue 1, MLS and the Champions League, plus the NFL, NBA, MLB, NHL, college football, men's college basketball and the PGA Tour. It has scores, standings, team pages with stats, news, Pick'em with friends, and a daily Trivia challenge.

## How it works

- `index.html` is the whole app (HTML, CSS and JavaScript in one file).
- Most data loads live from ESPN's public feed (`site.api.espn.com`) in the visitor's browser: scores, standings, schedules, rosters, player stats, team leaders and team news, for every team in every sport.
- `data.json` holds the hand-curated soccer layer: news, the featured match (lineups, TV, events), club storylines and last XI, and the fixture list for Arsenal, Manchester United and Villarreal, plus player stats, top scorers and squads. The page loads it on every visit.
- A scheduled Claude task refreshes `data.json` at 6:43 AM, 10:43 AM, 2:43 PM and 6:43 PM Central and commits only that file. It reads ESPN's feed first and falls back to ESPN's web pages. The 6:43 AM run also refreshes players, scorers and squads.
- `manifest.webmanifest`, `sw.js` and `icons/` make it installable ("Add to Home Screen"). `sw.js` caches the app on each device.
- Sign-in, Pick'em and Trivia use Supabase (`config.js`, `supabase/pickem.sql`, `supabase/trivia.sql`). Favorite teams are saved in the visitor's browser and synced to their account when signed in.

## Notes for making changes

- **Bump the cache version on every change to `index.html`.** Change `const SHELL='mhq-shell-vNN'` in `sw.js` (current: v82), and set `APPV` in `index.html` to the same number. The footer shows the number on a sports ball (a different ball each update), so anyone can check they have the latest.
- **ESPN date ranges:** ESPN now rejects `dates=YYYYMMDD-YYYYMMDD`, and college football ignores `limit` above 500. `getJSON()` turns any range into single days (12 days or fewer) or whole months, and merges the results, so code can keep asking for ranges.
- **Header:** the theme button, the My teams star and the LIVE badge are hidden with CSS, so the nav has room for full team names. Theme is in Settings, and My Teams is in the sport menu. `fitHeader()` still shortens names (ARS) or shows badges only when space runs out.
- **Settings** (`#settings` or `#s/<sport>/settings`, the gear button in the header, or Account → Settings on phones) are stored in `PREF`. That's the `mhq-prefs` key in the browser, copied to `USS.prefs` so they sync with the account. They cover:
  - sports order and hidden sports (`spAll()`, `spOrder()`)
  - the starting sport
  - theme (`mhq-theme-mode`: dark, light or auto)
  - time zone (`TZ`, `TZL`, `TZN`; changing it reloads the page)
  - ticker (all, my teams only, or off)
  - game lines (`linesOn()`)
  - leaderboard name
- **Golf** (`#s/golf/...`, `golfRoute()`) is separate from the team sports. Its pages are Home, My Players, Leaderboard (with hole-by-hole scorecards), Schedule (with past winners), Standings, Pick'em, Trivia and News.
  - **Live data:** comes from ESPN `golf/pga/scoreboard`.
  - **Past results:** fetched one event at a time and cached in the browser (`mhq-golf-res-<year>`). Standings are Matchday HQ points on a FedEx-like scale, because ESPN doesn't publish the FedEx Cup list.
  - **Followed golfers:** live in `USS.fav.golf`.
  - **Pick 3:** stored in the `pickem` table as `sport='golf'`, `event_id='<event>:<player>'`. A golfer graded `home` finished in the top 10.
- **Trivia** (`#trivia` or `#s/<sport>/trivia`, the Trivia tab next to Pick'em) has three parts.
  - **Daily Challenge:** 10 questions, the same for everyone. About 5 are live, from yesterday's ESPN finals, this morning's standings and the top scorers (`tvLive()`). The rest are classic questions from `trivia.json`. The first player of the day saves the set to `trivia_days`, so everyone gets the same questions.
  - **Scores:** one try a day, saved to `trivia_scores`, ranked by right answers with ties going to the fastest player. Practice rounds (classic questions only) don't count.
  - **Adding questions:** put them in `trivia.json`, correct answer first.
- **Lines & props tab (game pages, all US sports):** `usLinesTab()` shows the sportsbook's spread, total and moneyline from ESPN's `pickcenter` (DraftKings), a line-move alert when the favorite has flipped since opening plus key players listed Out, the moneyline's implied win chances (cut removed) next to ESPN's Matchup Predictor, each team's last-5 totals against the line, and player projections from each team's leaders (season averages, filter chips; Out players greyed; football players who've played only part of the season get no projection). Shown only when Settings → Game lines is on. Informational only, with a 21+/1-800-GAMBLER note.
- **Soccer Lines & props tab:** `mpLinesTab()` on soccer match pages: DraftKings three-way match result, total goals and handicap (from the match `summary` pickcenter), line-move and key-player-out alerts (our clubs' injuries), implied win/draw/win chances, each team's last-5 goal totals against the line with "both teams scored" counts, and projected chances to score or assist for each team's leaders (from ESPN's goals and assists leaders). Clashing team colours fall back to the away side's second colour. Golf has no lines yet (ESPN's feed doesn't carry golf odds).
- **Injuries and news:** US team pages have an Injury report card on the Overview, a full Injuries tab and the injury list under Roster (all sports, college included; ESPN's `injuries` feed, refreshed every 30 minutes). US game pages show ESPN's game preview story, both teams' injury reports (from the game `summary`) and the latest news about the two teams (`aboutTeams()` keeps stories tagged with them and drops league-wide roundups). Soccer: `clubs[key].injuries` ([name, status, what's wrong, expected return]) and `injuriesAsOf` in data.json are filled by the news refresh for Arsenal, Man Utd and Villarreal and shown on their club pages and match pages, with news falling back to data.json stories. `injRows()` draws ESPN injury lists.
- **Installing as an app:** `manifest.webmanifest` has the app name, icons, shortcuts (Scores, Pick'em, The Vault, Settings) and categories. Settings has a "Get the app" card (`appCard()`): the browser's own Install button where it offers one (`beforeinstallprompt`), step-by-step Add to Home Screen instructions on iPhone and Android, and a "You're using the app" note when opened from the home screen.
- **The Vault** (the daily run, code prefix `rn`) is the default Trivia game (`runPage()`); the multiple-choice Quiz is the other tab.
  - **Prompts:** Ballium/Krillion-style "Name a…" questions from the hand-written bank in `run.json` (players, clubs, managers, stadiums, countries, winners and records across every sport; 256 so far, plus about 50 more every Sunday). Each answer has a rarity rating from 1 (obvious) to 5 (deep cut) plus accepted spellings, and each prompt has one hidden 💎 gem. `open: true` marks lists that may not hold every right answer.
  - **No repeats:** a question is never used twice. `rnEnsureDay()` reads every earlier day in `run_days` and picks today's 7 only from questions no day has had (at most 3 soccer, 2 per other sport, 1 college, 1 golf); the first player saves them. Practice runs only use questions from earlier days that the player hasn't played or practised (tracked in `mhq-run-seen`). Keep adding prompts to `run.json`; ids must be unique and never reused.
  - **Scoring:** `rnScore()` starts from the rating (15/35/55/75/90 yards, gem 100) and, once friends have played, pulls toward how few of them gave the same answer; an answer nobody else gave gets +8. Tiers: Bandwagon, Fan, Ball Knower, Deep Cut, Sicko, One in a Million.
  - **The descent:** a new level every 100 yards, each a drawn, animated scene (`rnScene()`) shown in a viewing window above the question card: The Pitch, The Stands (a packed stadium seen from the seats), The Concourse, Players' Tunnel (players walking out toward the lit pitch), Locker Room (open lockers with gear from every sport), Trophy Room, The Vault. A progress bar under the heading names every section (`rnMeter()`), with a small runner (`RNGUY`) who runs to your new spot after each answer. All people in the game are blocky, Ballium-style characters drawn by `rnChar()` (front or back view, kit, shorts, socks, skin tone, hair style, number, fan clothes, running animation). Scores are in yards. Within a level a door swings open before each prompt; reaching a new level drops the camera down into it (`rncam`). Sounds are made in the browser (`rnSfx()`) and can be muted. Motion is switched off for people who ask their device for reduced motion.
  - **Streaks:** `rnStreak()` counts days in a row with a run (today once played, otherwise up to yesterday). It shows on the start screen ("play today to keep it going"), on the final page, as 🔥N beside names on the leaderboard (2+ days), and in the copied result.
  - **Final page:** once you've played, `rnSummary()` shows a "Final" screen: your yards, the section you reached, your rank today, a square per answer, a countdown to the next Vault, your answers, and the leaderboard (`rnBoardHTML()`) side by side, with friends' answers folded underneath. The separate leaderboard below the game only shows before you've played.
  - **Answers:** matched loosely (`rnMatch()`): any accepted spelling, part of a name (surname, first name, start of a word), the name with extra words, or a typo. If two answers fit equally, the player is asked to be more specific.
  - **Storage:** the first player saves the day's prompts to `run_days`, and each player's runs go to `run_scores` (`supabase/run.sql`).
- **Playoff brackets** share one component (`bracketHTML()`).
  - US Standings pages open with "If the playoffs started today", built from ESPN's `playoffSeed` (`usProjBracket()`). College football uses the CFP rankings or links to the real bracket (`cfbProjBracket()`).
  - The soccer Standings page shows the live MLS Cup Playoffs bracket (`mlsBracket()`, built from `MLSPOE`) and a Champions League knockout projection (`uclProj()`).
- **MLS** is live-only. Its table (both conferences), results and schedule come from ESPN (`usa.1`), not `data.json`.
- **Pull before editing.** The scheduled task pushes `data.json` four times a day, so run `git pull` first to avoid push conflicts. Leave `data.json` to the refresh task unless a change needs it.
- **Team pages share one layout across all sports.** That's a team-colored striped header (`thOpen()`), Overview and Stats tabs, and the same section styles.
  - Soccer favorites are rendered by `team()` and `teamStats()`.
  - A soccer team opened from a link but not followed uses the same page, through `TMPC`/`CL()`. Only teams that aren't in any league table fall back to `soccerClub()`.
  - Other sports use `usTeam()`, which also has Roster and Schedule tabs. Its helpers are `usGames`, `usWinsSvg`, `usScoreSvg`, `usLeaders`, `usStory` and `usMiniTable`. Division standings come from ESPN's `standings?level=3`.
- **Team colours:** `thOpen()` paints the header in the primary colour with stat cards, side band and bottom bar in the secondary. `teamAcc()` picks a version of the team's colours that reads well on the page. `applyTeamAcc()` then sets it as `--acc` on team pages, so tabs, headings, buttons and charts match the team. Game and match headers put each team's colour on its own side, with a two-colour bar under each team name (`.tnb`).
- **Team list:** `teams.json` lists all 1,380 teams in the NFL, MLB, NBA, NHL, college football, men's college basketball, Premier League, La Liga, Bundesliga, Serie A, Ligue 1 and MLS. Each team has its ESPN ID, name, abbreviation, league and colours. Rebuild it with `node scripts/build-teams.mjs`. The site uses it to colour badges for any team it doesn't already know. It deliberately has no logos: badges are original designs, not the teams' trademarked logos.
- **Badges** are labelled images (`role="img"` with the team name), drawn at a fixed size per spot. Teams with no colours on record get a neutral dashed placeholder with their abbreviation (`phBadge()`).
- **Followed soccer clubs load full squads and team news live** through `liveTeam()` and `wantS()`, with `data.json` as the fallback.
- **Pick'em** stages picks in the browser (`PK.draft`, saved in localStorage) until the visitor presses Submit (`pkSubmit()`). The leaderboard shows right, wrong and points (1 per correct pick).
- **Game lines** (spread, over/under, moneyline) come from ESPN's odds feed via `oddsOf()`. They're shown with `linesMini()` and `linesFull()` on scores, game pages and Pick'em cards. Game pages prefer the summary's `pickcenter`.
- **Where to watch:** `tvLinks()` turns every network or app into its own chip and links the ones in `TVL`. Add new networks to `TVL`.
- **US standings** (`usStandings()`): pro sports have Divisions, Conference (or League) and Whole league views from `standings?level=3`. College sports pick one conference at a time and show conference record first. `confName()` gives conferences their everyday names.
- **Wording:** the site says "Schedule", not "Fixtures", and "Standings", not "Tables".

Club badges are original designs in each club's colors, not official crests.
