---
title: Dumb Dead Man's Switch
menu: Dead Man's Switch
published: true
---

<{ :toc }>

<p class="slogan">The world's first statically generated dead man's switch</p>

**How can a website know if you're dead?** It could email you and do something if you don't reply... but how can a static site tell if you're dead? It can't? The server-side has no mind and the client-side can't be trusted. Raindeer achieves the impossible; a static site that acts as a dead man's switch without any user input or inactivity logic, just by using the passage of time to create a trustless system.

> [!NOTE]
> Raindeer is a dynamic web framework and could be used to make a **dynamic** dead man's switch too... but why trust a dynamic site to not break down when you're not around?

**Features:**
- 🌊 *Passive* - No logic deciding if you're inactive
- 👁️ *Trustless* - Not even the person with the secret link can access the site until the inactivity period is up
- 🍯 *Stable* - Static sites have less moving parts and less to go wrong
- 👤 *Personal* - Use the same static site for your personal website and dead man's switch

## How it works

You choose a period you can be inactive for, like a month. Each time you build your site within that period your secrets stay hidden. If you stop building then the person with the secret link will find them after the period is up.

Secrecy is achieved by leading the person with the secret link on a wild goose chase through thousands of random files, with the final file revealing the data. Each file holds a puzzle that takes a fast computer 10 minutes of hashing to solve, and solving it gives the name of the next file. A month is 4,320 files.

Building the site again replaces every file with a new chain. Anyone part way through the old chain finds the next file gone and has to start again from the beginning, so they can only finish if you stop building for the whole period.

> [!NOTE]
> The files must be followed one after another, as each file's name comes from solving the one before it. Server farms can't speed this up, because no amount of computers can work on the next step before the last one is solved.

**What's published:**
- The secret link's page and its first puzzle
- The chain of files, each holding the next puzzle
- The secrets, encrypted with a key that only the end of the chain gives

## Setup

**1. Add your secrets** to a `switch` folder next to `app`. Any files work, like letters, passwords or photos:
```
switch/
  letter.md
  keys/backup.txt
```

**2. Fill the pool with puzzles.** Puzzles take days to make, so `rain switch fill` makes them ahead of time in the background:
```bash
rain switch fill --count 3
```

It uses every core and saves each finished step, so you can stop it and run it again to carry on. Make puzzles for another period with `--period 2w`.

**3. Build your switch** each time you check in. This is instant:
```bash
rain switch build
```

It takes a puzzle from the pool, locks your secrets behind it and writes the files to `public/switch`. The puzzle's keys are then deleted. Deploy your site as usual.

It also writes the time each step opens to `config/switch-gate.json` for the [time gate](#time-gate).

**4. Share the link** printed by the build, like `/switch/4f9c1e….html`, with your trusted person.

## Configuration

Set the switch's options in `config/config.yaml`:
```yaml
switch:
  period: 2w
  path: for-alex
  host: cloudflare
  iterations_per_second: 10000000
```

- **period** - How long you can be inactive for, like `1mo`, `2w`, `10d` or `12h`. A month by default. A build only uses a puzzle made for its period.
- **path** - A human-readable link like `/switch/for-alex.html` that stays the same between builds. Without it each build makes a new random link.
- **host** - Where the [time gate](#time-gate) runs. `raindeer` by default, or `cloudflare` for a static site on Cloudflare Pages.

- **iterations_per_second** - How many PBKDF2 iterations a second the fastest computer you can buy runs on one core. 10 million by default. See [calibration](#calibration).

The `--period`, `--path` and `--host` flags override the config.

### Calibration

Puzzles are timed against the fastest computer you can buy, and computers get faster. Keep your switch calibrated by measuring the fastest computer you can get to:
```bash
rain switch speed
```

Then set `iterations_per_second` to the result, or a little higher for a margin. Browsers can run faster than `rain switch speed` as they use their own cryptography, so a browser on the same computer may be the better measure.

Puzzles are made for one speed, so after changing it run `rain switch fill` again. The build says when the pool's puzzles were made for another speed.

## Puzzle Pool

Puzzles are kept in `~/.raindeer/switch/pool` on your computer. Each puzzle holds the keys to the secrets it will lock, so it never goes in your repo or CI. A puzzle's clock only starts when it's published, so puzzles in the pool never expire.

Making a puzzle takes as much hashing as solving it, spread across every core. On a current Mac a month-long puzzle takes about 1 to 5 days depending on its cores. Building monthly uses one puzzle a month, so a few days of background filling every few months keeps the pool topped up. The build warns you how many puzzles are left.

## Solving

The trusted person opens the link and their browser follows the chain with a progress bar. Progress is saved in their browser so they can close the page and come back.

The puzzle runs on the browser's built-in cryptography at about the speed of native code. On a fast computer a month-long switch takes about a month in Chrome or Safari and about 2.5 months in Firefox.

The page only makes progress while it's open and visible. It keeps the computer awake while it's showing. Safari can pause it in a background tab.

It can also be solved without a browser by Raindeer on a computer with a C compiler:
```bash
rain switch solve https://example.com/switch/for-alex.html
```
The secrets are written to a `switch-secrets` folder. Progress is saved so it can stop and carry on.

## Time Gate

The puzzles are timed against the fastest computer you can buy, but faster hardware could still solve them early. The time gate stops that by refusing to serve each step until the fastest computer could have reached it. Step 100 opens 100 steps of time after the build, so the last step opens when the period is up however fast the solver is.

A step asked for too early is answered with a `429` and how long to wait. The browser and `rain switch solve` wait and carry on.

**Raindeer server:** The gate is built in. It reads `config/switch-gate.json` so deploy the `config` folder with the site.

**Cloudflare Pages:** Set `host: cloudflare` and the build also writes the gate as a Pages Function to `functions/switch/steps/[name].js`. Deploy the `functions` folder at the root of your Pages project next to the build output. Build and deploy the function each time with the switch, as it holds the new opening times.

> [!WARNING]
> A plain static host without functions can't refuse a file, so there the switch relies on the puzzles alone.

## Security

**Requirements:**
- `public/switch` must not be in a public repo. Keep the repo private, or deploy without committing it.
- The server must not list directories (most don't)
- `config/switch-gate.json` and the Cloudflare function list every step's name, so they're as private as `public/switch`

**What it protects against:**
- **The person with the link** can't find the secrets before the period is up. Every build resets their progress. The time gate holds them to the period even with faster hardware.
- **Your host, repo or CI** only sees encrypted files. Someone who copies every file still needs a month of computing to unlock them, but a build can't reset a copy they already have.

**What it doesn't protect against:**
- **Custom hardware on a copy.** The time gate only guards the link. Someone who copies every file skips it, and with custom chips could solve the puzzles many times faster than the fastest computers you can buy.
- **Breaking PBKDF2.** The puzzle relies on PBKDF2 with SHA-256 having no shortcut. Unlike prime number cryptography it isn't weakened by quantum computers in a meaningful way.

## Architecture

Each step's start is 32 random bytes. Running the start through PBKDF2 with SHA-256 for 10 minutes of the fastest core's time gives the step's end. PBKDF2 hashes again and again with each round depending on the last, and browsers run it natively. It runs in chunks of a million iterations so progress can be saved. The end then gives:
- **The next file's name** from a hash of the end
- **The next step's start** which is stored in that file masked with another hash of the end
- **The key to the secrets** in the last file, which are encrypted with AES-256-GCM

The pool can make every step at once because it chooses all the starts up front. Solving can only make one step at a time because each start is hidden until the step before it is solved.

## Multiple Secrets

Every file in `switch` is locked behind the same chain and revealed together. Different secrets for different people would need a switch each, which isn't supported yet.
