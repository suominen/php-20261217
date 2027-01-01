# PHP 2026-12-17 Tracking — Claude Code Context

This repository contains a living tracking document for the fifteen
PHP vulnerabilities fixed by the releases of 2026-12-17: **8.6.1**,
**8.5.14**, **8.4.29**, **8.3.38**, and **8.2.37**. The tracker is
named after the release date, not after a CVE: no one bug leads, and
the title, banner and prose must not pick one.

| CVE | Advisory | Title (short) | CVSS 4.0 |
|---|---|---|---|
| CVE-2026-151070 | GHSA-2pc2-jj6q-5rph | MySQLnd: string escaping bypass with the `gb18030` charset, leading to SQL injection | 9.3 critical |
| CVE-2026-151113 | GHSA-6mvj-rw88-vq2q | Apache module: use after free during internal redirects | 9.2 critical |
| CVE-2026-150630 | GHSA-q3c8-9r63-7m6r | Apache module: memory corruption after an included script is aborted | 9.2 critical |
| CVE-2026-150691 | GHSA-72xx-jh52-448m | OPcache: JIT memory corruption after a process is terminated during a compilation | 9.2 critical |
| CVE-2026-128988 | GHSA-8w5p-3fr7-83xp | Standard: shell escaping bypass with legacy charsets, leading to command injection | 9.2 critical |
| CVE-2024-8928 | GHSA-626f-5vcj-8h2p | Core: temporary files left behind by aborted requests can fill the disk | 8.7 high |
| CVE-2026-150185 | GHSA-m3cg-vcm6-v2vc | Standard: stale multibyte state in shell escaping can hang requests on ZTS builds | 8.7 high |
| CVE-2026-150739 | GHSA-2cjx-4p9f-p5vq | Date: unbounded loop in `DateTimeZone::getTransitions()` | 8.2 high |
| CVE-2026-151055 | GHSA-m3cq-rxj5-32q9 | SOAP: a WSDL schema attribute that refers to itself can crash PHP | 6.9 medium |
| CVE-2026-151056 | GHSA-2j6r-mvv5-p6pf | SOAP: WSDL schema group references without a depth limit can crash PHP | 6.9 medium |
| CVE-2026-151083 | GHSA-588p-2r25-9crr | MySQLnd: over-reads in greeting and column definition packets | 6.9 medium |
| CVE-2026-151112 | GHSA-jh9v-8282-q3w8 | PDO Firebird: a BLOB fetch can return uninitialized memory | 6.9 medium |
| CVE-2026-150690 | GHSA-846w-7xwm-8x7c | OPcache: shared cache type confusion can crash workers | 6.3 medium |
| CVE-2026-150728 | GHSA-8mvj-9vcm-2r68 | Session: files handler leaks path existence in strict mode | 6.3 medium |
| CVE-2026-150387 | GHSA-q8fm-p8fx-h6r6 | FPM: XSS in the sample status page | 5.3 medium |

All five branches are affected by all fifteen. The sources are the
GitHub advisories of `php/php-src`, the PHP 8 changelog, and the CVE
records (PHP is its own CNA; CVSS 4.0 only). The headless run cannot
reach GitHub, so the advisories are seed-time facts.

Twelve fix commits per branch name their advisory in the subject
(`Fix GHSA-…`; CVE-2026-128988 and CVE-2026-150185 share one). The
two OPcache fixes do not, so a backport of them can be hard to spot:

- CVE-2026-150691: "JIT: Reset func infos left by a killed compile"
- CVE-2026-150690: "Make OPcache hash entry publication and
  indirection atomic" (GH-24319, #25258)

State impact as the advisories do. Command execution was demonstrated
by PHP for CVE-2026-151113 (with known runtime addresses, so an ASLR
bypass is still needed) and CVE-2026-150630 (in a controlled
application); for CVE-2026-150691 PHP calls it potential. Don't claim
a public exploit or in-the-wild use until a source does. Two defaults
the page states were read from the source of each tag, because the
advisories word them too broadly: `session.use_strict_mode` is on by
default in 8.6, and `opcache.jit` is `disable` from 8.4, with
`opcache.jit_buffer_size` 0 before that.

The rendered site is published at <https://kimmo.cloud/php-20261217/>.

This is a package tracker, seeded from the template's `skeleton/` plus
`package/` overlay; its prose follows the earlier PHP trackers
`~/src/php-20261021` and `~/src/php-20260924` (both archived).

## Your task

Keep `site/content/_index.md` (the canonical tracker) up to date as the
tracked distributions pick up the 2026-12-17 PHP releases or backport
the fifteen fixes.

**In an interactive session**, rebuild with `make build` and publish
with `make dist` — publishing is externally visible, so ask first. **In
the scheduled headless run**, do neither: edit the pages, leave a commit
message and stop; the wrapper commits onto `auto-update`. `make` is
deliberately absent from that run's allowlist, and the publish happens
later, from a human-reviewed merge.

A scheduled background agent runs against this repo to refresh the
tracker on its own. If you find the file has been edited since you
last looked, that's likely why — re-read before assuming stale state.

To retire (archive) this tracker — when every tracked distribution has
shipped a fix, or the bug is otherwise no longer worth active tracking —
follow `~/src/cve-tracker-template/LIFECYCLE.md` § "Retiring a tracker".

## Repo layout

```
.
├── site/                                        # Hugo project
│   ├── content/_index.md                        # the tracker — single source of truth
│   ├── hugo.toml                                # config (subpath baseURL — don't break)
│   ├── assets/css/extended/custom.css           # CSS overrides (PaperMod extension point)
│   ├── assets/php-20261217-tracker.svg        # social-banner source (rasterised by `make banner`)
│   ├── static/php-20261217-tracker.png        # rendered OpenGraph banner (committed)
│   ├── layouts/partials/post_meta.html          # overrides PaperMod: adds labels + lastmod
│   ├── layouts/partials/extend_footer.html      # client-side table grouping + status tagging + code-copy
│   ├── layouts/shortcodes/details.html          # collapsible-section shortcode (verification log)
│   └── go.mod, go.sum                           # Hugo Modules — pulls PaperMod theme
├── scripts/                                     # auto-update agent: prompt + driver + lookups
│   ├── auto-update                              # wrapper the sweep's service runs
│   ├── auto-update-prompt.txt                   # prompt fed to headless Claude
│   ├── debian-versions                          # per-suite php8.X versions + changelog ids
│   ├── nixos-first-shipped                      # dates a channel's flip (see below)
│   ├── nixpkgs-versions                         # channel pins + ids the package directory names
│   ├── freebsd-ports-versions                   # pkg versions per branch + ids the port names
│   ├── openbsd-ports-versions                   # -current package versions + patch state
│   ├── pkgsrc-versions                          # pkg_info identifiers + patch state
│   ├── tracked-ids                              # the fifteen CVEs and GHSAs the lookups search for
│   ├── fetch                                    # the agent's only web client: listed origins only
│   ├── fetch-origins                            # the origins fetch and WebFetch may reach
│   ├── scratch                                  # stdin -> .scratch/<name> in the worktree
│   ├── xpath                                    # the agent's only xq: XPath over stdin or .scratch/<name>
│   ├── git-read                                 # the agent's only git: read-only subcommands, vetted options
│   ├── git-clones                               # the clones git-read -C may enter
│   ├── alas-cve                                 # kernel-tracker helper; unused here, carried from the template
│   ├── check-shape                              # prose and log size, group order (`make check`)
│   └── table-groups                             # the groups in table order, read by check-shape
├── tests/                                       # tests for the helpers (`make check`)
├── systemd/                                     # user-level service unit
│   └── php-20261217-tracker-update.service    # runs scripts/auto-update
├── flake.nix, .envrc                            # Nix dev shell: hugo + go + git + resvg + curl
├── Makefile                                     # `make build`, `make dist`, `make banner`, `make check`, `make check-live`
├── LICENSE                                      # CC BY 4.0
├── README.md                                    # user-facing project README
├── WEBSITE.md                                   # publication plan / decisions log
└── CLAUDE.md                                    # this file
```

## The tracker file (`site/content/_index.md`) — important constraints

- It has Hugo front-matter with these required fields: `title`,
  `description`, `layout: "single"`, `date` (published), `lastmod` (last
  updated). Keep all five; the rendering depends on them.
- The H1 has been stripped — Hugo emits the title from front-matter via
  PaperMod's single-post layout. Don't add an H1 back.
- The TOC is generated by PaperMod's auto-TOC. Don't add a manual TOC.
- The "Last updated" date lives in the `lastmod` front-matter field.
- **The tracker is for its human readers, not for you.** Write every
  section for the operator deciding whether their system is exposed —
  the bug, who can reach it, per-distro status, what to do. Keep out
  anything that only explains how the tracker is *built*: row-inclusion
  policy ("no row", "dead weight", "prose only"), verdict-axis or column
  mechanics ("recorded in prose, not columns", "sticky"), the page's own
  scoring ("flips a verdict", "earns a row its green mark", "does not
  change a row's status"), and tracking methodology. Those live here in
  `CLAUDE.md` (and `~/src/cve-tracker-template/DESIGN.md`) — stating
  them in the tracker too duplicates them and drifts. State the
  reader-relevant *fact* ("PHP 8.1 is EOL and unpatched —
  permanently vulnerable"), never the policy behind it, and what the host needs
  ("the only remedy is a fixed build"), never what the table does. In
  particular, when prose covers a row-less item (a dead series, an
  untracked release), end with the consequence and the way out for a
  host still on it ("no fix is coming — move to a supported PHP branch"), never with the row decision ("so it gets no row here") — the
  reader can see the table for themselves.
- **Per-distro `###` prose: shape and budget.** Open a section with one
  or two sentences; put anything enumerable (advisories, kernel series,
  streams, flake refs) in a bullet list; give every other idea its own
  short paragraph — none longer than about eight rendered lines. Before
  adding a sentence, check that it says something no table cell says:
  never restate a row's version, date, verdict, or *Status* note.
  Provenance (commit SHAs, "confirmed via …", mirror lag) belongs in the
  verification log. **When a row flips, rewrite the section to describe
  the current state** — never append "now fixed" / "has now" sentences to
  the old text. The section should read as if written fresh today.
- **One command per fenced code block, no inline comments.** Each `bash`
  code fence holds a single command with nothing after it on the line. Put
  any clarifying note in the prose *before* the block.

## Update workflow

1. Edit `site/content/_index.md` (or any file under `site/`).
2. Optional: `cd site && hugo server` for a preview at
   <http://localhost:1313/php-20261217/>.
3. `make build` — emits to `site/public/` (gitignored).
4. `make dist` — runs `make build`, then rsyncs `site/public/` to
   `haig:/php-20261217/` with `--delete`.

## Social banner

The OpenGraph / social-preview image is **generated**, not hand-edited:

- Source: `site/assets/php-20261217-tracker.svg` (a 1200×630 SVG — the
  standard OG size). Edit this.
- Output: `site/static/php-20261217-tracker.png`, produced by
  `make banner` (which runs `resvg`). Hugo copies it from `static/`
  into `public/` and PaperMod references it via the `cover:`
  front-matter.

The PNG is committed so `make build` / `make dist` never need a
rasteriser. Run `make banner` only after editing the SVG, then commit
the regenerated PNG.

`make banner` needs `resvg` and the **Roboto** font family installed.
The Nix flake provides `resvg`; on Debian, `apt install
fonts-roboto-unhinted` provides the font. resvg's `Fallback from
Roboto` warnings mean the SVG asked for something the Roboto faces
can't supply — only weights Roboto ships (400/500/700/900, *not* 800),
and only glyphs it covers (plain Latin text; no arrows or other
symbols — draw those as SVG `<path>`/`<polygon>`).

## What flips a verdict — all fifteen fixes, and only that

A row's verdict is one question: does this PHP build carry the fix for
**all fifteen CVEs**? Every tracked branch is affected by every one, so
a row is Fixed only when all are in. A backport of some but not all
leaves it `:x: Vulnerable`, with a Status note naming what is still
missing (`Vulnerable — CVE-2026-150690 unpatched`), or, when many are
missing, how many.

The threshold is the fixed release of **the row's own branch**:

| Branch | Fixed release |
|---|---|
| 8.6 | 8.6.1 |
| 8.5 | 8.5.14 |
| 8.4 | 8.4.29 |
| 8.3 | 8.3.38 |
| 8.2 | 8.2.37 |

nixpkgs, pkgsrc, and the FreeBSD and OpenBSD ports build pristine
upstream tarballs, so the version is the whole verdict there: nothing
needs to name a CVE. Each such vulnerable row's Status note names its
threshold (`needs 8.4.29`). A Debian row's note never does: Debian can
backport, so no upstream release is its threshold. Never compare across
branches: 8.5.13 is vulnerable although it is "later" than 8.4.29.

**Debian rows key on Debian's own per-CVE pages.** A suite's row is
Fixed only when each of the fifteen pages says fixed or not-affected
for that source package. The one use of the version is Staged (see the
Debian recipe).

**A distro backport** is a changelog entry or patch naming the CVE or
GHSA; the helpers report the ids from `scripts/tracked-ids` they find.
An id is a lead, not a verdict: read the patch it came from, and
remember that the two OPcache fixes may come in under their subjects
alone.

Exposure — `mod_php` or PHP-FPM, thread safety, the JIT, Firebird, the
status page — is reader guidance for the Advisories, Detection and
Mitigation sections. It is **never** a column or a `:warning:
Mitigated` verdict.

The combined *Patch status* table is the **single source** for every
row's versions, dates, and status — upstream and distros alike.
Columns: `Distribution | Release | Current version | First fixed |
Fixed since | Status`, with `{.distros}` on the line **immediately
after** the table. Upstream is the **first** "distribution", labelled
`PHP`, one row per branch; its prose lives in the `### PHP`
subsection. Distribution rows are **one per (release, PHP branch)
pair**, the branch named in the *Release* cell after an em dash, with
the release's default branch marked `(default)`:
`` `nixos-unstable` — `php85` (default) ``. Don't restate the table's
columns in prose, split the table, or add a column per CVE.

The version cells hold versions only, in the form the distribution
uses:

- **PHP**, **NixOS**, **nixpkgs:** the upstream release, `8.4.29`.
- **Debian:** the source package version, `8.4.28-1~deb13u1`.
- **FreeBSD ports:** what `pkg info` prints, `8.4.28_1`.
- **OpenBSD ports:** the version part of the package name, `8.4.28p0`.
- **pkgsrc:** the identifier `pkg_info -e` prints, `php84-8.4.28nb1`.

### When a distribution changes branch

Distributions add and drop PHP branches over the tracker's life. A
helper shows a tracked branch leaving (`absent` or `none`), but every
helper reads a fixed list and never shows a branch nobody has listed.
Look for those with the commands in step 2g of the prompt. Watch for:

- **A new branch in a tracked release** (`php86` reaching pkgsrc or
  OpenBSD, say): add a row within that release, judged against its own
  branch's fixed release, with a verification-log sub-bullet saying
  when it appeared. A branch that arrives already fixed is a release
  born fixed (see below). pkgsrc, FreeBSD, OpenBSD, and Debian list
  their branches in the helper's defaults, so a new one there needs an
  interactive session: report it in the commit message.
- **The default moving**: move the `(default)` marker and reorder the
  release's rows so the default comes first. Verdicts don't change.
- **A branch leaving a release** (`absent` or `none` where the table
  has a row): keep the row, frozen at its last *Current version* and
  verdict, and say in the prose that the release no longer carries that
  branch and what its users should move to. Remove a row only with the
  user's agreement. `make check` fails on an `absent` port until its
  (branch, port) pair is in `ALLOW_ABSENT` in
  `tests/test_shipped_defaults.py` (an interactive-session job).

PHP 8.2 reaches end of life on 2026-12-31. FreeBSD removed `php80` and
`php81` from `main` on the last day of theirs, so expect `php82` to go
the same way; other distributions may follow, with or without taking
8.2.37 first. The rule above covers it.

### Row order inside the table

Rows sharing a **Distribution** value must be **contiguous**.
`layouts/partials/extend_footer.html` renders each consecutive run as
one group heading row, so a row inserted between two `nixpkgs` rows
renders the label twice and breaks the grouping.

The groups come in the order `scripts/table-groups` lists them, and
so do the `###` sections and the verification log's entries;
`scripts/check-shape` fails `make check` and the scheduled run
otherwise, and when a Distribution cell belongs to no listed group.
A heading or log entry counts as a group's when it starts with the
group's name, so name a log entry for where it sorts. Add a
distribution to that file in the same change as its rows (an
interactive-session job: the headless run cannot edit `scripts/`).

Group order: PHP, Debian, FreeBSD ports, NixOS, nixpkgs, OpenBSD ports,
pkgsrc. Within a group, the releases:

- **PHP:** `8.6` down to `8.2`.
- **Debian:** sid → forky → 13 (trixie) → 12 (bookworm).
- **FreeBSD ports:** `main`, then `2026Q4`.
- **NixOS:** channels paired with their `-small` gate, newest release
  first: the unstable pair, the 26.11 pair, the 26.05 pair.
- **nixpkgs:** `master` branch, `release-26.11` branch,
  `release-26.05` branch, then `nixpkgs-26.11` and
  `nixpkgs-unstable`.
- **OpenBSD ports:** `-current`, then 8.0 `-stable`.
- **pkgsrc:** `pkgsrc-current`, then the quarterly branches descending.

Within each release: the default branch first, then the others
**descending** (8.5, 8.3, 8.2 under a default of 8.4). The NixOS pairs
are a deliberate exception to date order: the `-small` gate usually
leads its sibling by a day or two. Don't "fix" that.

## Routine run scope — live Current version, sticky verdict columns

The **Current version** column is **live**: refresh it for **every**
row on every run — upstream point releases and distro package versions
alike — and record any movement. A Current-version bump alone is a
real content change: record it and bump `lastmod`. The **verdict
columns are sticky**: *First fixed*, *Fixed since*, and *Status*
change **only** when a row actually flips (see *What flips a
verdict*). A version bump that does not carry the fix moves the
*Current version* cell and **nothing else**. A partial backport is the
one in-between case: the row stays `:x: Vulnerable`, and its Status
note changes to name the CVEs still missing. Staged is the
other: a move between Vulnerable and Staged, either way, changes
*Status* alone, and a Staged row's note follows the staged fix
(where it sits, which version); *First fixed* and *Fixed since* stay
`—`.

**Live versions appear only in the *Patch status* table.** Never
repeat a row's *Current version* value (or any other value the routine
run refreshes) in the `###` prose or the verification log. Prose and
log name series/lines (`the 8.4 branch`) and sticky facts (first-fixed
builds, ship/migration dates) only; a log entry records the *source
and method* for a live value (e.g. "*Current version* from
`scripts/debian-versions`"), never the value itself. A sticky fact
that happens to equal today's live value stays — it is recorded for
the event, not refreshed. A routine Current-version bump then edits
table cells (plus `lastmod`) and nothing else.

**Never record NixOS channel git-revisions** (the
`channels.nixos.org/<channel>/git-revision` pins) in the tracker — they
advance on nearly every run.

`xz -dc`, `grep`, `sort`, `tail`, and `jq` are in the headless allowlist —
use them for the snapshot pulls, `xz -dc` only as a bare stdin filter
(`… | xz -dc | …`). `curl`, `tee` and `git`
are not: every git command goes through
`~/src/php-20261217/scripts/git-read [-C <clone>] <subcommand> …`, which
runs the subcommands that only read, with the options it knows for
each, in the worktree or in a clone listed in `scripts/git-clones`
(`git-read -h` names them); every
web request goes
through `~/src/php-20261217/scripts/fetch <url>` (`-I` for headers
only), and a scratch file is written with
`… | ~/src/php-20261217/scripts/scratch <name>`, which saves
standard input as `.scratch/<name>` in the worktree (a `>` redirection
into the worktree is refused). `awk`, `sed`, `python3`, and `cat` are
not allowlisted either; the recipes below never need them. Pull only
PHP versions and advisory state — the tracker records no other
per-distro facts.

`sort` is allowed only as a stdin filter: `sort`, `sort -u` and
`sort -V`. `sort -o` is refused.

`date` is allowed as `date -u +%F` (its `-f` option is refused).
`xq` is not allowlisted (it reads any file named after its query):
XPath queries go through
`~/src/php-20261217/scripts/xpath [-n] [-s <name>] <query>`, which runs it on
standard input, or with `-s` on `.scratch/<name>`.

## Conventions for status entries

A *Status* cell is the emoji plus its one-word verdict, optionally
followed by an em dash and a short note. A note must add information
the row's other columns do not: don't restate the verdict (`Vulnerable
— no fix yet` just repeats `Vulnerable`) or the version already shown.
Keep a note only when it adds something — the release a
pristine-upstream row needs (`needs 8.4.29`), the CVEs a partial
backport still lacks, an advisory (`DSA-…`, `DLA-…`) or pkgsrc pull-up
ticket, or the audience of a row (`channel for non-NixOS Nix users`).
The verdicts:

- `:white_check_mark: Fixed` — the build carries every applicable fix
  (confirmed, not merely announced): set *First fixed* to the first
  fixed build and set *Fixed since*.
- `:warning: Staged` — the fix is committed but not yet in the
  user-facing channel. For example, a Debian upload accepted into
  unstable that the archive does not carry yet (the security tracker
  already names it as the fixed version), one accepted into
  `*-proposed-updates` and awaiting the point release, a pkgsrc
  pull-up requested but not yet committed to the quarterly branch, a
  nixpkgs bump sitting on a staging branch, or one on `master` or a
  `release-XX.YY` branch that a channel has not published (see the
  NixOS recipe).
  Staged is **not** a fix — *First fixed* and *Fixed since* stay `—`,
  and the prose or log names what is staged where (for a NixOS or
  nixpkgs row, the Status note does).
- `:x: Vulnerable` — at least one applicable fix is missing from the
  build.
- `:heavy_minus_sign: Not affected` — none of the fifteen applies to
  the row's version. Every tracked branch is affected by all fifteen,
  so no row this tracker carries can be.
- `:grey_question: Unverified` — not yet verified.

There is no `:warning: Mitigated` for this tracker: moving to PHP-FPM,
switching the JIT off, and the like are operator choices that leave the code vulnerable.

### "First fixed" and "Fixed since" columns

Both are **sticky**, set when a row flips to fixed, and stay `—` while
the row is vulnerable, staged, unverified, or not affected. *First
fixed* is the first release or package build carrying every applicable
fix — the branch's release for a `PHP` row, from the advisory /
changelog / version history for distro rows. The cell always holds a
PHP or package version: for a NixOS or nixpkgs channel row, the
PHP version the channel built at its first fixed release, never that
release's name. *Fixed since* is the date
it first held (see *"Fixed since" is derived, never "today"* below).
Only touch either if the verdict flips again or the recorded
first-fixed build turns out to have been wrong.

**A release born fixed has no *Fixed since* date.** A branch cut, or a
channel or release first published, *after* the fix landed in what it
was made from never shipped a vulnerable build, so no day exists on
which it was fixed — and its birth date in that column reads as a late
fix beside rows that really did flip. Leave *Fixed since* `—`, keep
*First fixed*, and say so in *Status*:
`:white_check_mark: Fixed — since the branch was cut` for a branch,
`:white_check_mark: Fixed — from its first release` for a channel or
release (a row whose *Status* already carries a note, such as a via
row, keeps that note). The birth date goes in the verification log.

### Verification log

The section has a fixed shape: a short reader-facing intro paragraph
stays **visible**, and the log body is collapsed inside a
`{{< details summary="Full verification log" >}} … {{< /details >}}`
shortcode wrapper (rendered by
`site/layouts/shortcodes/details.html`). Keep the intro and the
wrapper intact. Inside the wrapper the
subsections are `####` headings (h4 — below the ToC's `endLevel`, so
the collapsed content has no ToC anchors pointing into it).

Log entries are **one top-level bullet per source or topic**, opening
with a terse bold lead and the method attribution (e.g. `**Debian**
(via …):`), followed by **one fact per nested sub-bullet** — never run
multiple facts together into a paragraph-bullet. Sub-bullets follow
the table's ordering conventions.

**Budget and growth.** A lead names the topic and the source or method
and stops there — at most four lines, no facts. A sub-bullet holds one
fact in at most six lines; if it needs more, it is two facts. When a
run learns something new, add or edit a sub-bullet — never extend the
lead or append a clause to a neighbouring sub-bullet. Name each pairing
explicitly (`3344cfc` on 8.2, its counterpart on 8.3) rather
than relying on the order of an `A / B` list. `scripts/check-shape`
(run by `make check`) enforces these limits and the eight-line limit on
per-distro paragraphs and bullets. The headless agent runs it on
every run, before it finishes, and fixes what it lists. The
auto-update wrapper runs it again afterwards as the backstop, on
every run in which the worktree's page differs from `origin/main`,
and fails the unit while the page does not pass.

Update the section rather than appending a line per re-check. Edit the
relevant subsection in place — usually the one sub-bullet whose fact
changed. The log carries no dates of its own — the front-matter
`lastmod` is the document's only recency marker, so do not write
verification dates inline.

The log records **facts**, not run outcomes. Never write "no change",
"unchanged from prior run", "no verdict changes this run", or similar prose
anywhere in the tracker — an entry that is still accurate reports that by
staying untouched. This applies just as much on a run that *does* change
something real: update only the lines whose facts changed and leave every
other line exactly as it was.

### Date handling — first-seen / last-changed, not "today"

Dates in the prose are **first-seen / last-changed**, not "today". Only move
a date when the fact it qualifies changes. If the entire run is a no-op,
leave the file alone — nothing is then committed — and don't bump
`lastmod`.

## "Fixed since" is derived, never "today"

A row's *Fixed since* is the date the fix **actually became available**
in that release, derived from the source that shipped it. It is not the
date the agent noticed, and not the date of the run. Every ecosystem
tracked here has a way to derive it:

| Ecosystem | Derive from |
|---|---|
| PHP | the release date — 2026-12-17 for all five, from the tarballs and the announcements |
| Debian | sid: the fixed version's `first_seen` in <https://snapshot.debian.org/> (not the changelog's date, which can be a day earlier than the archive carried it); forky: the testing-migration date (see the Debian recipe); stable: the fixed version's `first_seen` in the `debian-security` archive on snapshot.debian.org for a DSA/DLA, or the point-release date |
| FreeBSD ports | the commit date of the bump on that branch (on `2026Q4`, the merge from head) |
| OpenBSD ports | `-current`: the commit date on `master`; 8.0 `-stable`: the package's date in the `packages-stable` index |
| pkgsrc | the commit date of the version bump or backport patch on that branch |
| NixOS / nixpkgs | `scripts/nixos-first-shipped` for channels; the date the fix landed on the branch (its first-parent merge) for the `master` / `release-26.11` / `release-26.05` branch rows |

For a row fixed by a partial backport followed by a later one, the
date is the one on which the **last** applicable fix arrived.

Once set, the date is **sticky**: it moves only if the verdict flips
again or the fixed version changes. Use `—` while a row is vulnerable,
staged, or unverified.

If a date genuinely cannot be derived, record the first-observation
date and say so in the verification log — don't pass it off as a ship
date.

## Upstream PHP — php.net

PHP has no local clone. The five `PHP` rows were fixed at seed; only
their *Current version* moves. It comes from php.net's release index,
one request per branch:

```sh
~/src/php-20261217/scripts/fetch 'https://www.php.net/releases/index.php?json&version=8.4&max=1' | jq -r 'keys[]'
```

**The index can lag a release.** At seed it still listed the November
releases hours after the announcements. Never move a `PHP` row
backwards: when the index shows an older version than the row, leave
the row alone. The changelog lists every release and settles a doubt:

```sh
~/src/php-20261217/scripts/fetch https://www.php.net/ChangeLog-8.php | grep -o 'id="8\.4\.[0-9]*"' | sort -V | tail -1
```

A later release that names one of the fifteen advisories again (a
reworked or incomplete fix) is a tracker change. One that announces new
CVEs is not: mention them in the commit message for the user.

### Summary scores — KEV, EPSS, exploitation

PHP's own CVSS 4.0 scores are the only ones at seed: NVD had none of
the fifteen records, EPSS had no data, CISA's ADP container was absent
from every CVE record, and KEV listed none. Check the CVE record of each tracked
CVE (the ADP container is CISA's):

```sh
~/src/php-20261217/scripts/fetch https://cveawg.mitre.org/api/cve/CVE-2026-151113 | jq -c '[.cveMetadata.cveId, ([.containers.adp[]? | .metrics[]? | .other? | select(. != null) | .content] )]'
```

Update the Summary and the log when CISA's SSVC *Exploitation* becomes
`poc` or `active`, or a KEV entry appears (the ADP container's `kev`
metric, or `cisaExploitAdd` in the NVD record). Then put
`EXPLOITATION SIGNAL:` and the details on the first line of the commit
message body. NVD rate-limits: read it only for a CVE whose record
changed.

```sh
~/src/php-20261217/scripts/fetch 'https://services.nvd.nist.gov/rest/json/cves/2.0?cveId=CVE-2026-151113'
```

One request covers EPSS for all fifteen:

```sh
~/src/php-20261217/scripts/fetch 'https://api.first.org/data/v1/epss?cve=CVE-2026-151070,CVE-2026-151113,CVE-2026-150630,CVE-2026-150691,CVE-2026-128988,CVE-2024-8928,CVE-2026-150185,CVE-2026-150739,CVE-2026-151055,CVE-2026-151056,CVE-2026-151083,CVE-2026-151112,CVE-2026-150690,CVE-2026-150728,CVE-2026-150387' | jq -r '.data | sort_by(.epss | tonumber) | .[] | "\(.cve)\t\(.epss)\t\(.percentile)\t\(.date)"'
```

When scores first appear, the Summary's row names the highest with its
CVE, percentile and scoring date. EPSS is rescored daily, so after that
rewrite it only when the run commits some other change anyway, or when
the highest score has moved by at least one percentage point, its
percentile by at least ten points, or the CVE holding it has changed.
Never commit for a smaller drift alone.

## Distros tracked

Debian, NixOS, and pkgsrc, as in the sibling trackers, plus the FreeBSD
and OpenBSD ports trees, which the user added at seed (2026-12-17).

| Rows | Source of truth |
|---|---|
| PHP 8.6 to 8.2 | php.net (above) |
| Debian sid, forky, 13 (trixie), 12 (bookworm) × the `php8.X` each carries | Debian security tracker (one page per CVE); versions from `scripts/debian-versions` |
| FreeBSD ports `main`, `2026Q4` × `php82` to `php86` | `scripts/freebsd-ports-versions` |
| NixOS `nixos-unstable`, `nixos-26.11`, `nixos-26.05`, and their `-small` channels | `scripts/nixpkgs-versions` at each channel's revision |
| nixpkgs `master`, `release-26.11`, `release-26.05` branches, `nixpkgs-26.11`, `nixpkgs-unstable` | `scripts/nixpkgs-versions` |
| OpenBSD ports `-current`, 8.0 `-stable` × 8.3 to 8.5 | `scripts/openbsd-ports-versions`; the package mirror and the CVS web for `-stable` |
| pkgsrc `pkgsrc-current`, `pkgsrc-2026Q4`, `pkgsrc-2026Q3` × `php82` to `php85` | `scripts/pkgsrc-versions` |

Other distributions (Ubuntu, Fedora, Rocky/RHEL, Alpine, Arch, Amazon,
Proxmox VE) are out of scope. Adding one later follows
`~/src/cve-tracker-template/LIFECYCLE.md` § "Which distros to track /
adding one", in an interactive session.

PHP 8.1 and older were end of life before the disclosure and get no
rows. Debian bullseye (LTS ended 2026-08-31), `pkgsrc-2026Q2` and
`nixos-25.11` had also stopped receiving updates: no rows, and don't
mention them on the page. A release that goes end-of-life *while
tracked* keeps its rows, frozen at their final verdict.

**`pkgsrc-2026Q4` was cut on 2026-12-26**, after trunk took the fixed
releases, so its rows are born fixed (see "A release born fixed has no
*Fixed since* date" above). `pkgsrc-2026Q3` was superseded that day,
its rows already fixed (2026-12-18, pullup tickets #7435–#7438): the
rows stay, and the helper still reads the branch.

**When `pkgsrc-2027Q1` is cut** (around the end of March), the helper
reads the new branch without its being listed and the routine run adds
its rows: see *A new quarterly branch* in the pkgsrc recipe. An
interactive session then adds the branch to `BRANCHES` in
`scripts/pkgsrc-versions` and names it here and in the prompt (the
headless agent cannot edit `scripts/`). The older quarterly's rows stay,
whatever their verdict: a row the tracker has carried is not removed
when its branch is superseded.

## The lookup helpers and `scripts/tracked-ids`

Five helpers read the distro state; each prints one tab-separated
line per row, never fetches a clone, fails loudly rather than
guessing (a missing branch or file, a page that no longer parses, a
failed fetch), and warns when a local clone looks stale. `-h`
documents each one's columns in full.

| Helper | Reads | Prints per row |
|---|---|---|
| `scripts/debian-versions` | the security tracker's source-package pages, the package changelogs | suite, source, version, upstream part, tracked ids the changelog names |
| `scripts/freebsd-ports-versions` | the FreeBSD ports clone on each tracked branch | branch, port, version as `pkg info` shows it, tracked ids the port directory names |
| `scripts/nixpkgs-versions` | the nixpkgs clone at each channel's revision | channel, one version per tracked expression, tracked ids the package directory names |
| `scripts/openbsd-ports-versions` | the OpenBSD ports clone on `master` | branch, port, package version, tracked ids `patches/` names |
| `scripts/pkgsrc-versions` | the pkgsrc clone on each tracked branch | branch, package, `pkg_info -e` identifier, PHP version, `default`, tracked ids `patches/` names |

The ids they search for live in `scripts/tracked-ids`, one per line:
every CVE the verdict keys on, plus any GHSA or vendor advisory id a
packager might cite instead. Matching is whole-word, so a tracked id
never matches inside a longer one. An id in a helper's last column is
a lead, not a verdict: read the changelog or patch it came from.

Invoke them by their absolute primary-checkout path
(`~/src/php-20261217/scripts/…`), for the same reason as
`nixos-first-shipped` below.

## Dating a NixOS channel flip — `scripts/nixos-first-shipped`

A channel's git-revision pointer only says where the channel is *now*,
so it cannot date a flip that happened before this run.
`nixos-first-shipped` lists the channel's published releases from the
`nix-releases` bucket, binary-searches them for the earliest whose
revision is a descendant of the fixing commit (containment is monotonic
along the release order), and reports that release's publication date.

Find the nixpkgs commit that shipped the fix, then date each channel.
**Pick it by subject, not by recency** — `log -1` on the package
directory returns the newest touch, which is only the fix until the
next point release or an unrelated cleanup. The wanted commit is the
bump to the first fixed version, or the one adding the CVE patch:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/nixos/nixpkgs log --format='%H %cd %s' --date=short origin/master -- pkgs/development/interpreters/php/default.nix
```

**Each PHP branch has its own bump commit** (`php84: 8.4.28 -> 8.4.29`),
and they can land on different days, so date every PHP branch of a
channel separately. Use `origin/release-26.11` or `origin/release-26.05`
for the release channels.

```sh
~/src/php-20261217/scripts/nixos-first-shipped nixos-unstable <commit>
```

Output is tab-separated: channel, release name, date. Channel names map
to the bucket as `nixos-<x>` → `nixos/<x>/`, `nixpkgs-unstable` →
`nixpkgs/` and `nixpkgs-<x>` → `nixpkgs/<x>/`.

**Invoke it by that absolute primary-checkout path, never as
`./scripts/…`.** A routine run executes inside the auto-update worktree,
where `scripts/` is the `auto-update` branch's copy; the
wrapper's guard compares it against `origin/main` only at start-up,
and the allowlist names only the primary checkout's copy, the reviewed one. This is
the same reason `ExecStart` points at the primary checkout's wrapper. The
worktree copy exists so the file is under version control — not to be
run. The wrapper allowlists each helper by the primary checkout's
absolute path and, when `~/src/<slug>` is the primary checkout (as
under the sweep), by its `~/src/<slug>/scripts/…` spelling, and it
renders the prompt's `@HELPERS@/<helper>` recipes to that absolute
path. A `./scripts/…` call is refused.

Two things to watch:

- Release-branch channels ship the **backport** commit from
  `origin/release-<version>`, not the `master` commit. Look the SHA up
  on the release branch and pass that one, or the search will never
  find a containing release.
- The clone must already contain both the commit and the release
  revisions. It is fetched before each run unless it was within
  the last two hours; the script fails loudly rather than guessing if
  a revision is missing.

Record the **release name** it prints in the verification log — not
in *First fixed*, which holds the PHP version built at that release
(the name ends in its revision; read the expression there with
`~/src/php-20261217/scripts/git-read -C ~/src/nixos/nixpkgs show <rev>:pkgs/development/interpreters/php/default.nix`).
Never record channel git-revisions in the tracker — they advance on
nearly every run.

## NixOS channel verification recipe

The agent reads package versions from a local nixpkgs clone at
`~/src/nixos/nixpkgs`. Each channel has a git-revision pointer at
`https://channels.nixos.org/<channel>/git-revision` (302 →
`releases.nixos.org`; `scripts/fetch` follows it, both origins being
listed in `scripts/fetch-origins`). The clone
is fetched before every run unless it was fetched within
the last two hours, so a fast-moving channel can still be ahead of it;
for interactive use refresh it yourself with
`git -C ~/src/nixos/nixpkgs fetch --quiet origin` first.

Track the two rolling channels, the channels of both current releases
(26.11 and 26.05), and the two channels for non-NixOS users:
`nixpkgs-unstable` and `nixpkgs-26.11`. Each release has one such
channel: it was named `nixpkgs-XX.YY-darwin` up to 26.05 and is plain
`nixpkgs-XX.YY` from 26.11 on, so neither `nixpkgs-26.05` nor
`nixpkgs-26.11-darwin` exists. `nixpkgs-26.05-darwin` is not tracked.
The `-small` variants have a lighter Hydra gate and usually lead their
siblings by hours to days. Which release channels are tracked changes
only in an interactive session.

**A release's rows are never retired.** A release that ships while
the tracker runs adds its rows, and the one it supersedes keeps
every row the tracker already has — channels, branch and
`nixpkgs-XX.YY` alike, fixed or not — frozen at their final verdict
once its channels stop updating. Removing a row needs the user's
agreement in an interactive session.

nixpkgs builds every PHP branch from one file,
`pkgs/development/interpreters/php/default.nix`, one `phpXY` attribute each,
at the same path on every tracked branch. The helper reads all five
attributes; its defaults cover the seven channels:

```sh
~/src/php-20261217/scripts/nixpkgs-versions
```

and the branch rows name their branches:

```sh
~/src/php-20261217/scripts/nixpkgs-versions branch:master branch:release-26.11 branch:release-26.05
```

Each line is the channel, then the versions of `php86`, `php85`,
`php84`, `php83` and `php82` in that order, then the tracked ids named
in the package directory. Every attribute is one row. nixpkgs builds
the pristine upstream release, so a version at or past its branch's
fixed release is fixed even when the last column is `-`.

**`none` in a column means the channel does not define that
attribute.** At seed `php82` is gone from `master`, the unstable
channels and 26.11 (removed 2026-10-21, merge `00e46e05`), and 26.05
never had `php86`: those pairs have no row. A `none` where the table
has a row means the branch has left the channel (see *When a
distribution changes branch*); a version where it has none, a new
branch. The ids column covers the whole directory, so it cannot say
which attribute a patch belongs to: read the expression before calling
a patched row Fixed.

A channel that has moved past the clone's last fetch prints an
`unresolved` row and the script exits 3 after the other channels:
record nothing for that channel this run — the other rows are still
good — and never read it as the package leaving the channel. Exit 1
is a failure, possibly after some rows: record nothing from it.

The helper does not print the default. `pkgs/top-level/all-packages.nix`
sets it (`php85` on `master` and `release-26.11`, `php84` on
`release-26.05` at seed):

```sh
~/src/php-20261217/scripts/git-read -C ~/src/nixos/nixpkgs show origin/master:pkgs/top-level/all-packages.nix | grep -E '^ *php = '
```

`services.httpd.enablePHP` runs a ZTS `mod_php`
(`nixos/modules/services/web-servers/apache-httpd` asserts it), and
`services.phpfpm` a non-ZTS `pkgs.php`. The `### NixOS` prose rests on
that.

**Cover flake users too.** A flake input like
`github:NixOS/nixpkgs/nixos-unstable` resolves to the git *branch* of
that name, which the channel bot advances to the published revision —
so an input following a channel name is answered by that channel's row.
The ungated branches are not: `master` and `release-XX.YY` carry the fix
from the moment it lands on them, usually a day or three before the
channel publishes it (a staging batch merge can reach the `-small`
channel the same day) — the window in which the channel's row reads
Staged. Track them as their own rows, reading them with
`branch:master` / `branch:release-XX.YY`.

**A row is Staged whenever the fix is upstream of it** (the user
decided this on 2026-12-06). A fix reaches a row along one of two
chains:

- `staging` → `staging-next` → `master` → `nixos-unstable-small`,
  `nixos-unstable`, `nixpkgs-unstable`
- `staging-XX.YY` → `staging-next-XX.YY` → `release-XX.YY` →
  `nixos-XX.YY-small`, `nixos-XX.YY`, `nixpkgs-XX.YY` (26.11 only)

For each row:

- **Fixed** — the row's own revision builds the package with the
  fix.
- **Staged** — it does not, but a branch earlier in its chain does.
  The note names the branch **nearest the row** that carries the fix
  and the version that branch builds:
  ``:warning: Staged — 8.4.29 on `master` `` for a channel that has
  not published a fix `master` has, ``Staged — 8.4.29 on
  `release-26.11` `` for a 26.11 channel behind its branch, and
  ``… on `staging` `` or ``… on `staging-next` `` in the unusual case
  of a fix routed through the staging branches.
- **Vulnerable** — the fix is nowhere in the row's chain. The chains
  do not cross: a fix on `master` or `staging` does not stage a
  `release-XX.YY` row or its channels, whose backport is not
  committed yet.

The channels of one chain are not upstream of each other: a fix that
`nixos-unstable-small` has published and `nixos-unstable` has not is
`on master` for the latter.

A branch carries the fix by the same test as a row: its own PHP
branch's fixed release or later, or patches read and confirmed to cover
all fifteen CVEs
— in the patch case the note is ``Staged — patches on `release-26.11` ``,
naming no version. If no upstream branch carries it any more (a
revert), the row goes back to `:x: Vulnerable`.

Read the staging branches with the same helper, on every run while
any NixOS or nixpkgs row is not Fixed:

```sh
~/src/php-20261217/scripts/nixpkgs-versions branch:staging-next branch:staging branch:staging-next-26.11 branch:staging-26.11 branch:staging-next-26.05 branch:staging-26.05
```

Rewrite the note when the staged fix moves along the chain, or when
the staged version changes; *First fixed* and *Fixed since* stay `—`
until the row's own revision has the fix, and rewrite the `### NixOS`
paragraph about a staged update with it. A row that already has an
audience note keeps it after a semicolon. If the staging read fails,
leave alone what depends on it — any move between Vulnerable and
Staged that rests on a staging branch, and any `on staging*` note;
flips to Fixed and `on master` / `on release-XX.YY` notes follow the
other reads.

The verification log records the commit that brought the fix to each
staging branch and the date it landed there — the branch's
first-parent entry, picked by subject. Both are sticky facts. If no
entry has the bump's subject, a merge made with its parents swapped is
hiding it: follow that merge's second parent. Where the fix sits now
is the Status note's to say, not the log's:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/nixos/nixpkgs log --first-parent --format='%h %cd %s' --date=short origin/staging -- pkgs/development/interpreters/php/default.nix
```

The nixpkgs group keeps the order given under *Row order inside the
table*: the branches, then `nixpkgs-26.11` and `nixpkgs-unstable`,
which republish `release-26.11` and `master`. No channel can be fixed
before the branch it derives from, which is a visible check on the
dates.

A branch row's *Fixed since* is the date the fix landed on that branch
(the rule and its rationale are in
`~/src/cve-tracker-template/DESIGN.md`).
`nixos-first-shipped` does not apply, since nothing publishes an
ungated branch. The branch's first-parent history gives the date; its
entry for the fix is the merge that brought it in, or the commit
itself if it was pushed directly:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/nixos/nixpkgs log --first-parent --format='%h %cd %s' --date=short origin/<branch> -- pkgs/development/interpreters/php/default.nix
```

The branch dates also bound the channel dates: no channel can be fixed
before the fix landed on the branch it derives from, which is a free
cross-check that the channel dates were derived rather than stamped.

Once a row reads **fixed**, its verdict columns stay put for any later
same-verdict change — including a routine upstream point release
already past the fix: don't touch *First fixed*, don't re-anchor *Fixed
since*. Its *Current version* still moves, per *Routine run scope*
above.

If `~/src/nixos/nixpkgs` is missing, fail loudly rather than guessing.

## pkgsrc verification recipe

pkgsrc (the NetBSD package collection; also used on SmartOS, macOS via
pkgin, etc.) lives in a local clone at `~/src/netbsd/pkgsrc`. Track
`origin/trunk` (= `pkgsrc-current`, the rolling tip), the current
quarterly stable branch, `origin/pkgsrc-2026Q4`, and its predecessor
`origin/pkgsrc-2026Q3`, superseded while tracked — quarterly
branches receive fixes by cherry-pick and can lag trunk by weeks, and
quarterly is what most pkgsrc hosts actually run.

Every branch's version sits in one file, `lang/php/phpversion.mk`
(`PHPxx_VERSION`), which also sets the default (`PHP_VERSION_DEFAULT`);
each `lang/phpXX/Makefile` adds its own `PKGREVISION`, the `nbN`
suffix. That bumps for many reasons besides security patches, so on its
own it implies nothing about the tracked CVEs.

```sh
~/src/php-20261217/scripts/pkgsrc-versions
```

It prints the branch, the package, the identifier `pkg_info -e`
reports, the PHP version, `default` or `-`, and the tracked ids the
package's `patches/` directory names. A version at or past its
branch's fixed release is fixed. A patch naming an id on an older base
is a partial or full backport: read it. An identifier of `?` means the
helper could not work the name out safely: read the Makefile on that
branch, and never record `?`.

Derive a flip's *Fixed since* from the history on the branch that
flipped, picking the commit by **content**: the oldest change of that
PHP branch's version that reaches its fixed release. On the quarterly
branch it is titled `Pullup ticket #NNNN …`:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/netbsd/pkgsrc log --format='%h %ad %s' --date=short -G '^PHP84_VERSION=' origin/pkgsrc-2026Q4 -- lang/php/phpversion.mk
```

For a backport patch, search the patches for each CVE instead:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/netbsd/pkgsrc log --format='%h %ad %s' --date=short -G 'CVE-2026-<id>' origin/pkgsrc-2026Q4 -- lang/php84/patches/
```

The Apache module (`www/ap-php`) and PHP-FPM (`www/php-fpm`) are
packages of their own, built from the same distfile and version, so
they get no rows.

If `~/src/netbsd/pkgsrc` is missing, fail loudly rather than guessing.

### A new quarterly branch

NetBSD cuts a quarterly branch every three months, at the end of
March, June, September and December. `scripts/pkgsrc-versions` reads
any quarterly branch in the clone that is newer than every one in its
list: it prints that branch's rows after the listed ones and names
the branch in a warning. **The routine run that first sees such rows
adds them to the tracker** — the same set of rows the older quarterly
has, in the same cell wording, directly above the older quarterly's
rows — with verdicts from the usual rule applied to what the new
branch builds.

**Expect a fixed row to be born fixed.** A quarterly branch is cut
from trunk and inherits its fixes, so a fix that was on trunk before
the cut has no commit of its own on the branch. The branch's own
history lists only what landed after the cut, oldest first:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/netbsd/pkgsrc log --first-parent --reverse --format='%h %cd %s' --date=short origin/trunk..origin/<branch>
```

Find the fixing commit on the new branch by content, as above. If it
is not in that list, the branch inherited it. Then:

- ***Fixed since*: none.** Leave the cell `—` and give the reason in
  *Status*: `Fixed — since the branch was cut`. A via row keeps its
  `via` note.
- ***First fixed*:** the identifier the branch built at the first
  commit the command above prints;
  `~/src/php-20261217/scripts/pkgsrc-versions -b <commit>` reads it.
- **Log the birth date instead:** the date on the first line the
  command above prints, the earliest day the branch can be shown to
  exist. If it prints nothing yet, record the date of the run and say
  so.

A row that is not fixed on the new branch gets the verdict and note
the usual rule gives it, and a fix that reaches the branch later, by
pull-up, is dated and versioned by the usual rules.

**The superseded quarterly's rows stay**, fixed ones included, and
the helper goes on reading that branch. pkgsrc maintains only its latest quarterly
branch, so rewrite the `### pkgsrc` prose for the new state: the new
branch is the current quarterly, and for a row still vulnerable on
the old one no fix is coming — a host on it moves to the new
quarterly or to `pkgsrc-current`. Add one sub-bullet for the cut to
the verification log's pkgsrc entry.

**Say in the commit message that the branch was cut and its rows
added.** That is how the cut gets noticed, and an interactive session
then finishes the job, which the headless run cannot (it edits no
`scripts/`): list the branch in the helper's `BRANCHES`, and name it
in `CLAUDE.md`'s tables and recipes and in the prompt. Nothing is
retired: the superseded quarterly keeps its rows whatever their
verdict, and stays in `BRANCHES`.

A package the new branch does not carry prints `absent` there and
gets no row. If the helper fails on the new branch, record nothing
for pkgsrc that run and say why in the commit message.

If `~/src/netbsd/pkgsrc` is missing, fail loudly rather than guessing.

**FreeBSD ports quarterly branches** — cut at the start of January,
April, July and October — are handled the same way:
`scripts/freebsd-ports-versions` reads a new one without its being
listed, prints its rows after the listed ones and names it in a warning,
and the routine run that first sees those rows adds them and reports the
cut in its commit message. There `origin/main..origin/<branch>` lists
the branch's own commits and
`~/src/php-20261217/scripts/freebsd-ports-versions -b <commit>` reads
the version at the first of them. A port the new branch does not carry
prints `absent` there and gets no row.

### The clone is the source; a commit mail is a one-off exception

The git clone is the only pkgsrc source to check. Don't poll
`mail-index.netbsd.org`, don't read the CVS tree, and don't go looking
for a newer source when the clone reports a row as vulnerable — a
package that hasn't been updated yet is the normal answer.

If the git conversion is down (it has happened, for hardware reasons),
a commit mail **the user hands over** may confirm an update the clone
cannot show yet; cite it in the tracker. Once a fact is recorded that
way it outranks a lagging clone: if a row is ahead of what
`scripts/pkgsrc-versions` reports, believe the tracker and leave the
row alone. Only revise such a row downwards once the clone has
advanced past the recorded date and still disagrees — that would be a
real reversal (a backed-out commit), not a stale mirror.

## FreeBSD ports verification recipe — `scripts/freebsd-ports-versions`

The ports tree is cloned at `~/src/freebsd/ports`; track
`origin/main` (the `latest` packages) and the current quarterly branch
`origin/2026Q4` — quarterly gets security fixes by merge and is what
the `quarterly` package set builds from.

```sh
~/src/php-20261217/scripts/freebsd-ports-versions
```

It reads `lang/php82` to `lang/php86` on both branches and prints the
version `pkg info` shows — DISTVERSION with `_N` for a PORTREVISION
and `,N` for a PORTEPOCH — and the tracked ids any file in the port
directory names. A pre-release prints as `pkg` writes it
(`8.6.0RC3` as `8.6.0.r3`). A `?` means the helper could not work the
version out safely: read the Makefile, never record `?`:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/freebsd/ports show origin/main:lang/php84/Makefile
```

**A PORTREVISION bump is not a fix.** The fix is the PHP branch's fixed
release or later, or patches under the port's `files/` covering all
fifteen. The default branch is `PHP_DEFAULT`, set per branch:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/freebsd/ports show origin/main:Mk/bsd.default-versions.mk | grep 'PHP_DEFAULT'
```

*Fixed since* is the commit date of the bump on that branch, found by
content; on the quarterly branch the commit is the MFH (merge from
head), which carries its own date:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/freebsd/ports log --format='%h %cd %s' --date=short -G '^(PORT|DIST)VERSION=' origin/2026Q4 -- lang/php84/Makefile
```

Binary packages lag the tree by days; the rows record the tree. The
Apache module (`www/mod_php8X`) builds from `lang/php8X` and gets no
row.

VuXML is FreeBSD's advisory source, and `pkg audit` reads it. Count
the lines naming a tracked CVE:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/freebsd/ports show origin/main:security/vuxml/vuln/2026.xml | grep -c -E 'CVE-2026-(151070|151113|150630|150691|128988|150185|150739|151055|151056|151083|151112|150690|150728|150387)|CVE-2024-8928'
```

VuXML has one file per year, so from January count in `2027.xml` too
once it exists. At seed there was no entry, so `pkg audit` passed a
vulnerable PHP. When an
entry appears, read its version ranges and rewrite that paragraph of the
`### FreeBSD ports` prose. A VuXML entry never flips a row: only the
port's version does.

When FreeBSD cuts `2027Q1` (early January), the helper reads it without
its being listed and the routine run adds its rows above the `2026Q4`
ones: see *A new quarterly branch* in the pkgsrc recipe. An interactive
session then puts the branch into the helper's `BRANCHES`. The `2026Q4`
rows stay, whatever their verdict.

If `~/src/freebsd/ports` is missing, fail loudly rather than guessing.

## OpenBSD verification recipe — `scripts/openbsd-ports-versions`

The ports tree is cloned at `~/src/openbsd/ports`; its GitHub mirror
carries **only `master`** (`-current`), so the `-stable` rows are read
from the package mirror and the CVS web instead.

```sh
~/src/php-20261217/scripts/openbsd-ports-versions
```

It reads `lang/php/8.3`, `8.4` and `8.5` on `origin/master` and prints
the version part of the `-main` package's name, with `pN` for a
REVISION and `vN` for an EPOCH, plus the tracked ids `patches/` names.
Record it as printed. A `?` means the helper could not work the version
out safely: read the port's Makefile and `lang/php/Makefile.inc`, never
record `?`. `lang/php/8.6` exists but is commented out of
`lang/php/Makefile`, so it is not built and has no row. The default is
`MODPHP_VERSION`:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/openbsd/ports show origin/master:lang/php/php.port.mk | grep '^MODPHP_VERSION'
```

*Fixed since* for a `-current` row is the commit date on
`origin/master`, found by content:

```sh
~/src/php-20261217/scripts/git-read -C ~/src/openbsd/ports log --format='%h %cd %s' --date=short -G '^PHP_VERSION' origin/master -- lang/php/8.4/Makefile
```

The 8.0 `-stable` rows have two sources. The `packages-stable` index
shows what a host can install; a rebuilt package appears there with its
build date:

```sh
~/src/php-20261217/scripts/fetch https://cdn.openbsd.org/pub/OpenBSD/8.0/packages-stable/amd64/ | grep -A1 -E 'href="php-8[^"]*"'
```

The file name carries the version (`php-8.4.28.tgz`). The date on the
line after it is a flip's *Fixed since* on the run that first sees the
fixed version. OpenBSD rebuilds the whole set from time to time, which
redates every file, so never re-derive a recorded date from it. The
port on the `OPENBSD_8_0` branch shows what the next rebuild carries:

```sh
~/src/php-20261217/scripts/fetch 'https://cvsweb.openbsd.org/checkout/ports/lang/php/8.4/Makefile?rev=OPENBSD_8_0' | grep PHP_VERSION
```

The three states:

- **Fixed** — `packages-stable` has the branch's fixed release or
  later: that package is *First fixed*.
- **Staged** — the `OPENBSD_8_0` port is at the fixed release and the
  index has no such package yet (`Staged — 8.4.29 committed, package not
  built yet`).
- **Vulnerable** — neither.

**A rebuilt package of an older version is a lead, not a verdict.** If
`-stable` carries the fixes as patches instead, read them from the CVS
web and flip only when they cover all fifteen.

If `~/src/openbsd/ports` is missing, fail loudly rather than guessing.

## Debian verification recipe

One command reads every tracked suite's version and what its
changelog says:

```sh
~/src/php-20261217/scripts/debian-versions
```

It prints one line per suite and source package the suite carries
(`php8.2`, `php8.4`, `php8.6`; a source the suite lacks prints
`absent`). The version is the one apt installs: the `<suite>-security`
one where the security archive is ahead (DSA / DLA uploads land
there first), otherwise the plain suite's — a point release can put
the main archive ahead, and the helper compares the two with the
host's `dpkg`
rather than always preferring the security row. A tracked id in its
last column means the changelog names it; confirm the verdict on the
security tracker's per-CVE page, which renders without JavaScript and
WebFetch can read directly:

```
WebFetch https://security-tracker.debian.org/tracker/CVE-2026-<id>
```

**The tracker's own verdict is authoritative.** Never compare a Debian
version against the upstream first-fixed release: Debian backports the
patch onto much older versions, so a version compare reads every fixed
suite as vulnerable. This is the single most common way a package
tracker goes wrong.

There is one page per CVE; read all fifteen, and in each the
lines for the row's own source package. A row is **Fixed** only when
every page says fixed or not-affected (see *What flips a
verdict*). A DSA that closes some of them leaves the row `:x:
Vulnerable` with a note naming the CVEs still open, and the DSA id and
what it closed go in the `### Debian` prose and the log.

**A fix the tracker has not recorded yet is Staged.** The tracker can
lag an upload. When `scripts/debian-versions` shows a suite's
`php8.X` with an upstream part at or past its branch's fixed release,
or with all fifteen CVEs in its last column, while a page is missing or still
lists the suite as vulnerable, the row is `:warning: Staged — in the
archive, security tracker pending`: *First fixed* and *Fixed since* stay `—`,
and the `### Debian` prose says what was uploaded. This is the one
use of the version on Debian, and it never makes a row Fixed: the row
flips on the run that finds the tracker caught up, dated by the usual
rule, and goes back to Vulnerable if the fixed-looking version leaves
the archive first.

Once a suite reads **fixed**, its *First fixed* cell is sticky: a
packaging rebuild after the fix (a `-N` increment, or a `+debNuM` bump)
moves *Current version* only, per *Routine run scope* above. Keep
*First fixed* at the version that introduced the fix, and don't
annotate the prose with "that's a later packaging update".

Each row's *Fixed since* is the date that **suite** first carried the
fixed version. For sid that is the fixed version's `first_seen` on
snapshot.debian.org — the day the archive carried it, which can be a
day after the changelog's date. For example, for `php8.4`:

```
~/src/php-20261217/scripts/fetch 'https://snapshot.debian.org/mr/package/php8.4/<version>/srcfiles?fileinfo=1'
```

That dates the upload to unstable, which is **not** forky's
date: the build reaches testing only after the age delay and
autopkgtests, often a week or more later. Never copy sid's date to
forky. forky's date is the UTC day the fixed version entered testing.
The `php8.4 <version> MIGRATED to testing` entry on the package news page
narrows it down, but the entry can be dated a day late:

```
~/src/php-20261217/scripts/fetch 'https://tracker.debian.org/pkg/php8.4/news/'
```

Confirm the day on snapshot.debian.org, which keeps every past state of
testing. List the versions testing's source index holds at a UTC
timestamp `<ts>` (e.g. `20261005T120000Z`), and bisect until the fixed
version's first appearance falls within one UTC day:

```
~/src/php-20261217/scripts/fetch 'https://snapshot.debian.org/archive/debian/<ts>/dists/testing/main/source/Sources.xz' | xz -dc | grep -E '^(Package|Version):' | grep -A1 -x 'Package: php8.4' | grep '^Version:'
```

The index can hold several versions of one source package at once,
older ones first: besides the suite's own it keeps sources that other
packages in testing were built with, a stable release's among them.
Testing has migrated once the fixed version is in the list; the first
line alone says nothing.

If snapshot does not show the migration yet, record the date the run
first saw forky at the fixed version and say so in the verification
log. A stable suite's date is the day its DSA/DLA upload reached the
security archive — the same snapshot query, reading the
`debian-security` entry's `first_seen` — or the point release that
carried the fix.

At seed none of the fifteen pages existed ("Not found"). That means the
tracker has not recorded the CVE yet, never that a suite is
unaffected.

**The default branch** comes from `php-defaults`: the binary `php`
package's version names it (`2:8.6+108` is 8.6). Read it per suite
(`sid`, `testing`, `trixie`, `bookworm`) at a recent timestamp; a
transition can be held back in testing (`2:8.6+107.really.8.4` is
8.4):

```sh
~/src/php-20261217/scripts/fetch 'https://snapshot.debian.org/archive/debian/<ts>/dists/sid/main/binary-amd64/Packages.xz' | xz -dc | grep -A12 -x 'Package: php' | grep -m1 '^Version:'
```

sid is the canary — new uploads go to unstable first; forky inherits
via the usual sid → testing migration. The stable suites advance only
via DSAs (regular security) or DLAs (LTS).

## Key sources to monitor

| Source | URL |
|---|---|
| PHP 8 ChangeLog | <https://www.php.net/ChangeLog-8.php> |
| PHP release index (JSON) | <https://www.php.net/releases/index.php?json&version=8.4&max=1> |
| php-src advisories (interactive sessions only) | <https://github.com/php/php-src/security/advisories> |
| CVE Services API (JSON) | <https://cveawg.mitre.org/api/cve/CVE-2026-151113> |
| NVD API (JSON — the NVD web page is JS-only) | <https://services.nvd.nist.gov/rest/json/cves/2.0?cveId=CVE-2026-151113> |
| EPSS API (JSON) | <https://api.first.org/data/v1/epss?cve=CVE-2026-151113> |
| Debian security tracker | <https://security-tracker.debian.org/tracker/CVE-2026-151113> |
| OpenBSD `packages-stable` | <https://cdn.openbsd.org/pub/OpenBSD/8.0/packages-stable/amd64/> |
| NixOS security tracker (JS-only) | <https://tracker.security.nixos.org/> |

In an interactive session the advisory pages render only through
JavaScript; read the same data from the REST API,
`https://api.github.com/repos/php/php-src/security-advisories/<GHSA>`.

## Build environment

- Hugo **≥ 0.158.0** (PaperMod's minimum); the standard edition
  suffices — no Sass or image processing in this site. Debian apt is
  too old: `go install github.com/gohugoio/hugo@latest`, kept current
  with `gup update` (see `~/src/cve-tracker-template/NEW-TRACKER.md`
  § "Host prerequisites (Debian)").
- Go (any recent version) — for Hugo Modules to pull PaperMod, and to
  build Hugo itself.
- `xz` (Debian package `xz-utils`) on the auto-update host — decompresses
  snapshot.debian.org's past `dists/testing` indexes when dating a
  forky fix.
- The Nix flake provides Hugo, Go, and these for an interactive shell:
  `nix develop` (or `cd` in if direnv is set up). The service unit
  runs on the host `PATH`, though, so the auto-update host still needs
  the apt packages — the `apt install` line in `NEW-TRACKER.md`
  § "Host prerequisites (Debian)" lists them.

## Auto-update worktree

The auto-update job works in a dedicated git worktree at
`~/src/auto-update/php-20261217`, checked out on a single long-lived
branch named `auto-update`. A run is three stages: the wrapper merges
`origin/main` forward into that branch, hands off to headless Claude,
which edits the pages and leaves a commit message, and then commits what
changed onto `auto-update` only — never a new branch, switch, push, or
PR. Merges of `auto-update` into `main` are manual.

One-time setup (from the primary checkout at `~/src/php-20261217`):

```
git worktree add -b auto-update ~/src/auto-update/php-20261217 main
```

The wrapper runs `git fetch origin` and `git merge origin/main` under
`set -e`, so the repo needs a GitHub `origin` with `main` pushed or every
scheduled run aborts before doing anything. A freshly `git init`'d tracker
must `git remote add origin https://github.com/suominen/php-20261217.git` and
`git push -u origin main` before the unit is worth installing.

**The sweep runs the wrapper from the primary checkout, not from the
worktree.**  `ExecStart` points at `<primary>/scripts/auto-update`, and the
wrapper reads its prompt from there too, so what executes is always code you
have reviewed and merged to `main`.  What the agent writes is committed to
`auto-update`, so everything on that branch is untrusted: after merging `origin/main`
forward the wrapper refuses to run unless the worktree is `origin/main`
plus changes under `site/content/` — the headless run may edit only the
`*.md` pages there — and it refuses outright if it was invoked from inside the
worktree at all.  Under `site/content/` it also refuses anything not
named `*.md` (Hugo runs a `_content.gotmpl` there as a template), a
`CLAUDE.md` or `CLAUDE.local.md`, anything dot-named (`.claude/`, `.gitattributes`),
and anything that is not a plain file (a symlink, a nested
repository).  The commit stage holds what the agent left to the same
rules before it commits, and refuses the commit otherwise.  A `.git`
anywhere under `site/content/` is refused before the commit stage
runs any git command, and removed by the next run's prepare stage:
git would run what such a repository's configuration names, so the
wrapper's git never looks inside one.  Before any
of that the wrapper checks the two pointers
every git command there runs through: the
worktree's `.git` file must name its entry under
`<primary>/.git/worktrees/`, and that entry must point back at the
worktree and, through its `commondir`, at `<primary>/.git`.  A
worktree with a `.git` directory of its own is refused.  Both pointer
files are read-only in every stage, and the wrapper checks them
again at the start of each.  A wrapper
change therefore takes effect on the next run after you merge it to `main`,
with no re-exec dance.

Under the guards is a kernel-level boundary, without which they are
advisory: they rest on Claude Code's permission rules, and one
command those pass that writes a file (`git log --output` was one)
writes anywhere this user can.  The
wrapper starts each stage as a transient systemd unit of its own
(`systemd-run`), with everything read-only (`ProtectSystem=strict`)
except what that stage must write:

- **prepare** — the worktree and the tracker's own `.git`;
- **agent** — the pages under `site/content/` and the worktree's
  `.scratch/` directory.  Not the rest of the worktree (its
  `.claude/`, `scripts/`, `CLAUDE.md`), and nothing of git's: the
  agent cannot commit, stage, or touch a ref;
- **commit** — the tracker's own `.git`.

A stage does not see the home directory either.  In its place is an
empty read-only one (`TemporaryFileSystem=`) holding only what the
wrapper binds into it: this checkout, the worktree and the user's git
configuration for every stage, and for the agent also the clones in
`scripts/git-clones`, `claude` itself, and of `~/.claude` what
configures Claude Code: `settings.json`, the Markdown at its top, and
the `hooks`, `skills`, `plugins`, `agents`, `commands` and `rules`
directories with what their links lead to (plus a `session-env` and a
`projects` directory of its own).  Nothing else under `~` exists
there: no other project, no other dotfile, no key, none of Claude
Code's history, and not `~/.claude.json`.  `/run/user`, where the
user's bus and agent sockets are, is empty too.  A recipe that starts reading
something new under `~` needs it named: a clone in
`scripts/git-clones`, anything else in the wrapper's `agent_shown`.

Where `.git` is writable, its `hooks`, `config` and `info` are not:
the first two are executable code, and `info/attributes` would apply
to every path in the worktree.  The shared clones are read-only
throughout; units of their own fetch them first
(the `refresh-clone@.service` instances this tracker's unit names).
The headless token's env file is not in any stage's home; the token
itself is in the environment of the agent stage's `claude` process
only, which runs each Bash command under `bubblewrap` without it and
out of sight of that process.  The service unit
that the sweep starts writes nothing: it runs the wrapper, and the
stages' output comes back into its journal.  It still sees the home
directory, read-only and with `InaccessiblePaths` over the credential
files, because the wrapper works out from it what to show each stage.

A run that fails before its commit (the agent out of budget, a
refused commit) commits nothing, and the next run discards what it
left edited, listing it in the journal first.  So does a change made
by hand in the auto-update worktree: do not edit there.

The `~/.claude/projects` the agent's stage gets is a directory of its
own, so it reads no
other project's transcripts or auto-memory there and writes none (the
wrapper switches auto-memory off as well).  Its own transcripts — the
only per-command record of what a run was allowed and refused — are
therefore not under `~/.claude/projects` but under
`~/.local/state/php-20261217-tracker-update/`, in a directory named
for the worktree's path, one `.jsonl` per run.
The guard above also refuses to run while any ignored file sits in the
worktree — a gitignored `.claude/settings.local.json` would otherwise
survive `git clean` and grant permissions to every later run, and a
`site/_vendor/` would replace the theme in a build.  So never build or
run the tests in the auto-update worktree: `site/public/` or a
`__pycache__/` there stops the next run until it is removed.

The network is bounded by origin, not by HTTP method: the agent has no
`curl`, only `scripts/fetch`, which contacts just the origins in
`scripts/fetch-origins` (redirect hops included), and WebFetch is
granted for the same hosts.  The list is reviewed code like the rest of
`scripts/`; when a recipe starts reading a new source, add its origin
there, or the run will report it unreachable.  The lookup helpers check
their own arguments too: a base URL must be the real one or a loopback
test server, names keep to a plain character set, and git ignores the
configured commands of any repository named with `-r`.

A refusal is a stop-and-look rather than something to clear reflexively —
it means a file that should only ever arrive by merge was rewritten on the
branch, or one was planted beside it.  The journal lists each file
under the check that caught it; look at every one before doing
anything else (`git -C ~/src/auto-update/<slug> diff origin/main --
<file>` for a tracked file).

To run a refresh immediately (same path the sweep takes):

```
systemctl --user start php-20261217-tracker-update.service
```

It is a `oneshot`, so the command blocks until the run finishes;
follow its output with
`journalctl --user -u php-20261217-tracker-update`. Run the trackers
**one at a time**, never in parallel — they share the reference clones
under `~/src`.

The tracker has no timer of its own. The `pending-auto-updates` sweep
(`~/src/pending-auto-updates`) starts every active tracker's service in
turn at 05:05 and 17:05 and mails one summary of the runs; a tracker is
active when its worktree exists under `~/src/auto-update/` and its
service unit is installed. Wire it with a relative symlink:

```
ln -sr ~/src/php-20261217/systemd/php-20261217-tracker-update.service \
       ~/.config/systemd/user/
systemctl --user daemon-reload
```

`~/src/pending-auto-updates/bin/pending-auto-updates -n` then lists the
tracker without running anything. Never add a per-tracker timer: it
would race the sweep on the shared clones, and the sweep's mail reports
any that is enabled.

## Tearing down the auto-update

1. `rm ~/.config/systemd/user/php-20261217-tracker-update.service`
2. `systemctl --user daemon-reload`
3. `rm -r ~/.local/state/php-20261217-tracker-update` (the runs'
   transcripts), once nothing in them is still wanted

Finally, from `~/src/php-20261217`:
`git worktree remove ~/src/auto-update/php-20261217` and
`git branch -d auto-update`. Removing the unit without the worktree (or
the reverse) shows up as misconfigured in the next sweep's mail.

## License

The tracker content is licensed under **CC BY 4.0** (see `LICENSE`).
Copyright © 2026 Kimmo Suominen. The site footer credits both the author
and the licence.
