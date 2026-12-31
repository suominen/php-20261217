---
title: "PHP 2026-12-17 security releases — 15 CVEs across 8.2–8.6"
description: "PHP 8.6.1, 8.5.14, 8.4.29, 8.3.38, and 8.2.37 fix 15 vulnerabilities, five of them critical — upstream, Debian, FreeBSD, NixOS, OpenBSD, and pkgsrc patch status tracker"
layout: "single"
date: 2026-12-17
lastmod: 2026-12-31
cover:
  image: "php-20261217-tracker.png"
  alt: "PHP 2026-12-17 security releases — patch status tracker"
  hiddenInSingle: true
---

## Summary

| Field | Detail |
|---|---|
| Releases | PHP **8.6.1**, **8.5.14**, **8.4.29**, **8.3.38**, and **8.2.37**, released 2026-12-17 |
| Advisories | 15, each with its own CVE ID — see [Advisories](#advisories) |
| Highest severity | **9.3 critical** (CVSS 4.0, scored by PHP): CVE-2026-151070. Four more are 9.2 critical, three are high, and seven are medium |
| Types | Memory corruption in the Apache module and the JIT, SQL injection, shell command injection, disk exhaustion, denial of service, information leaks, cross-site scripting |
| Affected | Every PHP release before the five above; PHP 8.1 and older are end of life and get no fix from PHP |
| Who is exposed | Depends on the bug: most need a particular server setup, setting, or coding pattern — see [What each bug needs](#what-each-bug-needs) |
| KEV / EPSS | Not listed in KEV; highest EPSS is CVE-2026-151113 at 7.44% (95th percentile, scored 2026-12-30) |
| Public exploit | None named by PHP. Its advisories say command execution was demonstrated in testing for CVE-2026-151113 (with known memory addresses) and CVE-2026-150630 (in a controlled application) |
{.summary}

All five releases fix the same 15 vulnerabilities. Two of the critical
ones sit in the Apache module (`mod_php`) and do not affect PHP-FPM. The
others depend on how PHP is configured or on what the application does,
so one host is rarely exposed to all of them.

> :information_source: **Each branch has its own fixed release.** A host
> on PHP 8.4 needs 8.4.29, not 8.6.1. Distributions can also backport
> the fixes to an older version number, so compare with the row for your
> distribution rather than with PHP's own version.

## Advisories

| Advisory | CVE | Bug | Severity |
|---|---|---|---|
| [GHSA-2pc2-jj6q-5rph][ghsa-2pc2] | CVE-2026-151070 | MySQLnd: string escaping bypass with the `gb18030` charset, leading to SQL injection | 9.3 critical |
| [GHSA-6mvj-rw88-vq2q][ghsa-6mvj] | CVE-2026-151113 | Apache module: use after free during internal redirects | 9.2 critical |
| [GHSA-q3c8-9r63-7m6r][ghsa-q3c8] | CVE-2026-150630 | Apache module: memory corruption after an included script is aborted | 9.2 critical |
| [GHSA-72xx-jh52-448m][ghsa-72xx] | CVE-2026-150691 | OPcache: JIT memory corruption after a process is terminated during a compilation | 9.2 critical |
| [GHSA-8w5p-3fr7-83xp][ghsa-8w5p] | CVE-2026-128988 | Standard: shell escaping bypass with legacy charsets, leading to command injection | 9.2 critical |
| [GHSA-626f-5vcj-8h2p][ghsa-626f] | CVE-2024-8928 | Core: temporary files left behind by aborted requests can fill the disk | 8.7 high |
| [GHSA-m3cg-vcm6-v2vc][ghsa-m3cg] | CVE-2026-150185 | Standard: stale multibyte state in shell escaping can hang requests on ZTS builds | 8.7 high |
| [GHSA-2cjx-4p9f-p5vq][ghsa-2cjx] | CVE-2026-150739 | Date: unbounded loop in `DateTimeZone::getTransitions()` | 8.2 high |
| [GHSA-m3cq-rxj5-32q9][ghsa-m3cq] | CVE-2026-151055 | SOAP: a WSDL schema attribute that refers to itself can crash PHP | 6.9 medium |
| [GHSA-2j6r-mvv5-p6pf][ghsa-2j6r] | CVE-2026-151056 | SOAP: WSDL schema group references without a depth limit can crash PHP | 6.9 medium |
| [GHSA-588p-2r25-9crr][ghsa-588p] | CVE-2026-151083 | MySQLnd: over-reads in greeting and column definition packets | 6.9 medium |
| [GHSA-jh9v-8282-q3w8][ghsa-jh9v] | CVE-2026-151112 | PDO Firebird: a BLOB fetch can return uninitialized memory | 6.9 medium |
| [GHSA-846w-7xwm-8x7c][ghsa-846w] | CVE-2026-150690 | OPcache: shared cache type confusion can crash workers | 6.3 medium |
| [GHSA-8mvj-9vcm-2r68][ghsa-8mvj] | CVE-2026-150728 | Session: files handler leaks path existence in strict mode | 6.3 medium |
| [GHSA-q8fm-p8fx-h6r6][ghsa-q8fm] | CVE-2026-150387 | FPM: XSS in the sample status page | 5.3 medium |

PHP scored every advisory with CVSS 4.0 only. All five branches are
affected by all 15, but three bugs behave differently between them:

- **CVE-2026-150739** — on 8.2 and 8.3 the calculation never ends by
  itself; on newer branches it can take hours.
- **CVE-2026-151056** — 8.4.26, 8.5.11, 8.6.0, and later already reject
  cyclic references, but still crash on long chains.
- **CVE-2026-150728** — needs `session.use_strict_mode`, which is on by
  default in 8.6 and off by default in 8.5 and older.

### What each bug needs

**Apache with `mod_php`**

- **CVE-2026-151113** — a local `ErrorDocument` handled by PHP, such as
  `ErrorDocument 400 /err.php`, and any PHP URL the attacker can reach.
  One unauthenticated request with a malformed chunked upload crashes a
  worker. Other internal redirects, such as those made by `virtual()`,
  may work too.
- **CVE-2026-150630** — a page that includes another PHP script through
  `virtual()` or server-side includes, where the included script is cut
  short by a fatal error, the time limit, or the client disconnecting.

**OPcache**

- **CVE-2026-150691** — the JIT switched on, which it is not by default,
  and a PHP process that dies in the middle of a compilation. The most
  practical case is Apache with threads and a thread-safe `mod_php`,
  where a crash in one thread ends the others; PHP-FPM's
  `request_terminate_timeout`, off by default, is another. Every process
  sharing the cache can then crash until PHP is restarted. PHP considers
  code execution possible.
- **CVE-2026-150690** — requests arriving while scripts are added or
  changed, as during a deployment. OPcache is on by default. The result
  is a crashed worker.

**MySQL and Firebird clients**

- **CVE-2026-151070** — a connection using the `gb18030` character set,
  chosen by the application or by the server's default, with
  `mysqli_real_escape_string()`, `PDO::quote()`, or PDO's emulated
  prepared statements (the default for MySQL). Connections using
  `utf8mb4` are not affected.
- **CVE-2026-151083** — connecting to a malicious or impersonated MySQL
  server, which can read a few bytes of PHP's memory.
- **CVE-2026-151112** — the same for a Firebird server through PDO, where
  stale memory ends up in the data returned to the application.

**Shell commands**

- **CVE-2026-128988** — request data passed to `escapeshellcmd()` or the
  fifth argument of `mail()`, with an older multibyte character set
  (GBK, GB18030, Big5, Shift_JIS, or EUC-TW) in use by PHP or by the
  shell. Unix hosts using the C locale or UTF-8 for both are not exposed.
  Windows is, with a Chinese, Japanese, or Korean system code page.
- **CVE-2026-150185** — a thread-safe (ZTS) PHP, one of those older
  multibyte locales set with `setlocale()`, and request data in `escapeshellarg()` or
  `escapeshellcmd()`. Threads hang. PHP-FPM on most Linux systems is
  not thread-safe PHP, and so not affected.

**Any web-facing PHP**

- **CVE-2024-8928** — PHP run as CGI, PHP-FPM, or LiteSpeed. Any URL
  handled by PHP will do, with no login: requests that fail at the right
  moment leave their temporary files behind until the disk is full. File
  uploads, on by default, are the demonstrated route.

**Particular functions and features**

- **CVE-2026-150739** — request data used as a timestamp for
  `DateTimeZone::getTransitions()` or `timezone_transitions_get()`. One
  request can crash a PHP process, or keep it busy until PHP's hard
  timeout, 32 seconds by default. With no time limit, on thread-safe PHP,
  or on Windows, it stays busy for hours or indefinitely.
- **CVE-2026-151055** and **CVE-2026-151056** — `SoapClient` or
  `SoapServer` loading a WSDL file an attacker controls; PHP crashes.
- **CVE-2026-150728** — file-based sessions in strict mode, and a
  directory with a name starting `sess_` in the session directory. It
  reveals only whether a path exists.
- **CVE-2026-150387** — an administrator viewing the PHP-FPM status
  through the bundled `status.html`. Anyone who can send a request can
  plant the script that then runs in the administrator's browser.

## Patch status

A row is **Fixed** once its package closes all 15 vulnerabilities, by
carrying its branch's 2026-12-17 release or later, or by backporting the
fixes. *Current version* is what the release ships today, and *First
fixed* the first build with every fix.

Most distributions offer several PHP branches side by side. The one
marked *default* is what the unversioned `php` package or attribute
selects.

| Distribution | Release | Current version | First fixed | Fixed since | Status |
|---|---|---|---|---|---|
| PHP | 8.6 | `8.6.1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| PHP | 8.5 | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| PHP | 8.4 | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| PHP | 8.3 | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| PHP | 8.2 | `8.2.37` | `8.2.37` | 2026-12-17 | :white_check_mark: Fixed |
| Debian | sid (unstable) — `php8.6` (default) | `8.6.1-2` | `8.6.1-1` | 2026-12-17 | :white_check_mark: Fixed |
| Debian | sid (unstable) — `php8.4` | `8.4.28-3` | — | — | :x: Vulnerable |
| Debian | forky (testing) — `php8.6` (default) | `8.6.0-6` | — | — | :x: Vulnerable |
| Debian | forky (testing) — `php8.4` | `8.4.28-3` | — | — | :x: Vulnerable |
| Debian | 13 (trixie) — `php8.4` (default) | `8.4.29-1~deb13u1` | `8.4.29-1~deb13u1` | 2026-12-17 | :white_check_mark: Fixed — DSA-6720-1 |
| Debian | 12 (bookworm) — `php8.2` (default) | `8.2.37-1~deb12u1` | `8.2.37-1~deb12u1` | 2026-12-17 | :white_check_mark: Fixed — DLA-4993-1 |
| FreeBSD ports | `main` — `php85` (default) | `8.5.14_1` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `main` — `php86` | `8.6.1_1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `main` — `php84` | `8.4.29_1` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `main` — `php83` | `8.3.38_1` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `main` — `php82` | `8.2.37` | `8.2.37` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `2026Q4` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `2026Q4` — `php86` | `8.6.0.r3_1` | — | — | :x: Vulnerable — needs 8.6.1 |
| FreeBSD ports | `2026Q4` — `php84` | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `2026Q4` — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| FreeBSD ports | `2026Q4` — `php82` | `8.2.37` | `8.2.37` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-25 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable` — `php86` | `8.6.1` | `8.6.1` | 2026-12-25 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable` — `php84` | `8.4.29` | `8.4.29` | 2026-12-25 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable` — `php83` | `8.3.38` | `8.3.38` | 2026-12-25 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable-small` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable-small` — `php86` | `8.6.1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable-small` — `php84` | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-unstable-small` — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11` — `php86` | `8.6.1` | `8.6.1` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11` — `php84` | `8.4.29` | `8.4.29` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11` — `php83` | `8.3.38` | `8.3.38` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11-small` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11-small` — `php86` | `8.6.1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11-small` — `php84` | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-26.11-small` — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05` — `php84` (default) | `8.4.29` | `8.4.29` | 2026-12-19 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05` — `php85` | `8.5.14` | `8.5.14` | 2026-12-19 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05` — `php83` | `8.3.38` | `8.3.38` | 2026-12-19 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05` — `php82` | `8.2.37` | `8.2.37` | 2026-12-19 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05-small` — `php84` (default) | `8.4.29` | `8.4.29` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05-small` — `php85` | `8.5.14` | `8.5.14` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05-small` — `php83` | `8.3.38` | `8.3.38` | 2026-12-18 | :white_check_mark: Fixed |
| NixOS | `nixos-26.05-small` — `php82` | `8.2.37` | `8.2.37` | 2026-12-18 | :white_check_mark: Fixed |
| nixpkgs | `master` branch — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `master` branch — `php86` | `8.6.1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `master` branch — `php84` | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `master` branch — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.11` branch — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.11` branch — `php86` | `8.6.1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.11` branch — `php84` | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.11` branch — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.05` branch — `php84` (default) | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.05` branch — `php85` | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.05` branch — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `release-26.05` branch — `php82` | `8.2.37` | `8.2.37` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-26.11` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-26.11` — `php86` | `8.6.1` | `8.6.1` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-26.11` — `php84` | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-26.11` — `php83` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-unstable` — `php85` (default) | `8.5.14` | `8.5.14` | 2026-12-25 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-unstable` — `php86` | `8.6.1` | `8.6.1` | 2026-12-25 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-unstable` — `php84` | `8.4.29` | `8.4.29` | 2026-12-25 | :white_check_mark: Fixed |
| nixpkgs | `nixpkgs-unstable` — `php83` | `8.3.38` | `8.3.38` | 2026-12-25 | :white_check_mark: Fixed |
| OpenBSD ports | `-current` — `lang/php/8.4` (default) | `8.4.29p0` | `8.4.29p0` | 2026-12-17 | :white_check_mark: Fixed |
| OpenBSD ports | `-current` — `lang/php/8.5` | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| OpenBSD ports | `-current` — `lang/php/8.3` | `8.3.38p0` | `8.3.38p0` | 2026-12-17 | :white_check_mark: Fixed |
| OpenBSD ports | 8.0 `-stable` — `lang/php/8.4` (default) | `8.4.29` | `8.4.29` | 2026-12-17 | :white_check_mark: Fixed |
| OpenBSD ports | 8.0 `-stable` — `lang/php/8.5` | `8.5.14` | `8.5.14` | 2026-12-17 | :white_check_mark: Fixed |
| OpenBSD ports | 8.0 `-stable` — `lang/php/8.3` | `8.3.38` | `8.3.38` | 2026-12-17 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-current` — `php84` (default) | `php84-8.4.29nb2` | `php84-8.4.29nb1` | 2026-12-17 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-current` — `php85` | `php85-8.5.14nb2` | `php85-8.5.14nb1` | 2026-12-17 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-current` — `php83` | `php83-8.3.38nb2` | `php83-8.3.38nb1` | 2026-12-17 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-current` — `php82` | `php82-8.2.37nb2` | `php82-8.2.37nb1` | 2026-12-17 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-2026Q4` — `php84` (default) | `php84-8.4.29nb2` | `php84-8.4.29nb2` | — | :white_check_mark: Fixed — since the branch was cut |
| pkgsrc | `pkgsrc-2026Q4` — `php85` | `php85-8.5.14nb2` | `php85-8.5.14nb2` | — | :white_check_mark: Fixed — since the branch was cut |
| pkgsrc | `pkgsrc-2026Q4` — `php83` | `php83-8.3.38nb2` | `php83-8.3.38nb2` | — | :white_check_mark: Fixed — since the branch was cut |
| pkgsrc | `pkgsrc-2026Q4` — `php82` | `php82-8.2.37nb2` | `php82-8.2.37nb2` | — | :white_check_mark: Fixed — since the branch was cut |
| pkgsrc | `pkgsrc-2026Q3` — `php84` (default) | `php84-8.4.29` | `php84-8.4.29` | 2026-12-18 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-2026Q3` — `php85` | `php85-8.5.14` | `php85-8.5.14` | 2026-12-18 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-2026Q3` — `php83` | `php83-8.3.38` | `php83-8.3.38` | 2026-12-18 | :white_check_mark: Fixed |
| pkgsrc | `pkgsrc-2026Q3` — `php82` | `php82-8.2.37` | `php82-8.2.37` | 2026-12-18 | :white_check_mark: Fixed |
{.distros}

### PHP

PHP maintains five branches. 8.4, 8.5, and 8.6 are in active support and
get ordinary bug fixes as well; 8.2 and 8.3 get security fixes only. 8.4
joins them when its active support ends on 31 December 2026.

PHP 8.2 reaches end of life on 31 December 2026, two weeks after this
release. Plan the move to a newer branch now: later vulnerabilities will
not be fixed in it by PHP.

PHP 8.1 and every older branch are already past end of life. Most of
these bugs are many years old, so those branches are vulnerable too. A
host still on one needs a vendor that backports the fixes, or a
supported branch.

### Debian

Debian packages each PHP branch as its own source package:

- **sid** — `php8.6` (default)
- **forky** — `php8.6` (default)
- **trixie** — `php8.4`
- **bookworm** — `php8.2`, with updates from the LTS team

The unversioned `php`, `php-cli`, and `php-fpm` packages only pull in the
default branch, so look at the `php8.X-*` packages for what a host runs.

Debian's stable suites normally receive new PHP point releases as
security updates, published in the suite's `-security` archive. A host
without that archive in its APT sources will not get them.

sid's `php8.6` closes all 15 issues, so a sid host with that package
installed is covered. forky's `php8.6` is still a pre-fix version; forky
gets the fix once `php8.6` migrates from sid.

Debian has removed `php8.4` from both sid and forky. No fix is coming
for it there: a host on either suite that still runs `php8.4` needs to
move to `php8.6`.

trixie's `php8.4` closed all 15 issues in its latest security-archive
upload, so a trixie host with that archive enabled is covered.

bookworm's `php8.2` closed all 15 issues in its latest security-archive
upload too, so a bookworm host with that archive enabled is covered.

### FreeBSD ports

FreeBSD packages PHP as `lang/php8X` ports, and packages come from two
branches of the ports tree:

- **`2026Q4`** — the `quarterly` packages, which a FreeBSD release uses
  unless configured otherwise; `lang/php82` through `lang/php86`
- **`main`** — the `latest` packages; `lang/php83` through `lang/php86`

`main` has removed PHP 8.2 as it reaches end of life. A host on the
`latest` packages that still runs `php82` should move to `php83` or
newer, as that branch gets no further updates there.

`2026Q4` was branched with a release candidate of PHP 8.6, not a
finished release. Use `latest` for PHP 8.6.

The Apache module (`mod_php85`) and the extensions (`php85-soap`,
`php85-session`, and others) are packages of their own, and several hold
affected code. Upgrade every package of a PHP branch together.

FreeBSD's VuXML database now lists all 15 vulnerabilities, covering
`php82` before 8.2.37 up through `php86` before 8.6.1, along with the
matching `mod_php8X` Apache modules. `pkg audit` on a host with an
unpatched port reports them.

### NixOS

nixpkgs builds each branch as an attribute: `php83` through `php86` on
unstable and 26.11, and `php82` through `php85` on 26.05. The unversioned
`php` is `php85` on unstable and 26.11, and `php84` on 26.05.

PHP 8.2 was removed from unstable and 26.11. A host that still needs it
has only 26.05, and only until PHP 8.2 reaches end of life.

The two common ways to serve PHP differ in exposure:

- `services.phpfpm` uses an ordinary `php`, without thread safety, unless
  a pool sets `phpPackage`.
- `services.httpd.enablePHP` uses a thread-safe Apache module. Both
  `mod_php` bugs and CVE-2026-150185 can apply to it.

`nixpkgs-unstable` and `nixpkgs-26.11` are the channels for Nix users
outside NixOS — on macOS or another Linux distribution; `nixpkgs-26.11`
publishes `release-26.11`, on its own schedule.

#### Flake users

A flake input such as `github:NixOS/nixpkgs/nixos-26.11` follows the
channel of the same name, so use that channel's rows. The `master`,
`release-26.11`, and `release-26.05` branches receive a fix first, before
the channels built from them have finished testing.

A flake keeps the revision in its lock file. Run `nix flake update` and
rebuild to get a fix that has reached the channel.

### OpenBSD ports

OpenBSD has 8.3, 8.4, and 8.5, with 8.4 as the default. PHP 8.2 and 8.6
are not packaged.

- **`-current`** — snapshots
- **8.0 `-stable`** — the current release; `pkg_add -u` installs its
  updates

The `pN` at the end of a version counts OpenBSD's own rebuilds and
changes. It does not by itself mean a security fix. The Apache module and
the CGI program are subpackages, `php-apache` and `php-cgi`, updated
together with the main package.

`-current` and 8.0 `-stable` both carry the fix for all three branches
now, in the port tree and the published package set alike —
`pkg_add -u` on either picks it up.

### pkgsrc

pkgsrc, used on NetBSD, SmartOS, macOS, and elsewhere, has `lang/php82`
through `lang/php85`, with 8.4 as the default. PHP 8.6 is not packaged.

- **`pkgsrc-current`** — the development branch
- **`pkgsrc-2026Q4`** — the stable quarterly branch, which receives
  security fixes from `pkgsrc-current`
- **`pkgsrc-2026Q3`** — the quarterly branch it superseded

All three branches close all 15 issues. `pkgsrc-2026Q4` was branched from
`pkgsrc-current` after the four updates were committed there, so it
has carried them from the start.

`pkgsrc-2026Q3` received the same four updates before the cut, via
four pullup tickets, one per branch. It gets no further fixes — a
host still on it should move to `pkgsrc-2026Q4`.

`lang/php56` and `lang/php74` are still there for old applications. Both
branches are long past end of life and have none of these fixes. Move to
a supported branch.

The Apache module (installed as `ap24-php84`, for example) and extensions
such as `php84-soap` and `php84-opcache` are packages of their own, and
several hold affected code. Upgrade them along with PHP itself.

## Detection

Check the installed packages rather than running `php -v`: a host can
have several PHP branches, and the one serving the web need not be the
one on the command line. Restart PHP-FPM or Apache after upgrading, since
running processes keep the old code.

### Debian

List the PHP packages with their state and version:

```sh
dpkg-query -W -f='${db:Status-Abbrev} ${Package} ${Version}\n' '*php8*'
```

Lines starting `ii` are installed; `libapache2-mod-php8.X` is the Apache
module. Compare the version with the row for
your suite and branch.

### FreeBSD

List PHP, its extensions, and the Apache module:

```sh
pkg query -x '%n %v' '^(mod_)?php8[0-9]'
```

### NixOS

List the PHP versions the running system uses:

```sh
nix-store -q --requisites /run/current-system | grep -- '-php-[0-9]'
```

Projects built from a flake or a `nix-shell` carry their own PHP, which
this does not show.

### OpenBSD

```sh
pkg_info -e 'php-*'
```

### pkgsrc

List PHP, its extensions, and the Apache module:

```sh
pkg_info | grep -E '^(ap[0-9]+-)?php[0-9]'
```

### Whether Apache runs PHP itself

The two `mod_php` bugs matter only if Apache loads the PHP module. On
Debian, look for a `php8.X` line among the enabled modules:

```sh
a2query -m
```

### Whether the JIT is on

Ask the PHP that serves the web, here Debian's PHP-FPM 8.4:

```sh
php-fpm8.4 -i | grep '^opcache\.jit'
```

The JIT cannot run if `opcache.jit` is `disable` or
`opcache.jit_buffer_size` is `0`. With `off` and a non-zero buffer, a
pool or the application can still switch it on. On 8.2 and 8.3, setting
a buffer size is enough to enable the JIT; 8.4 and later also need
`opcache.jit` set.

## Mitigation

Upgrading is the only fix for all 15. Until a package is available, these
settings close or narrow individual bugs.

**Server configuration**

- **Apache module** — switch to PHP-FPM, which avoids CVE-2026-151113 and
  CVE-2026-150630. If that is not possible:
  - For CVE-2026-151113, set `ErrorDocument 400 default` and
    `ErrorDocument 500 default`, and check that no virtual host or
    rewrite rule brings a PHP error page back. Other redirects inside
    Apache remain a possible route.
  - For CVE-2026-150630, stop including PHP scripts through `virtual()`
    and server-side includes.
- **JIT** — set `opcache.jit=disable` and restart PHP
  (CVE-2026-150691). A restart also clears a cache that is already
  damaged.
- **Uploads** — keep `post_max_size` and the web server's own body limit
  well below `memory_limit`, give `upload_tmp_dir` a file system of its
  own, and set `file_uploads=Off` where uploads are not needed
  (CVE-2024-8928). This reduces the risk but does not remove it.
- **Leftover temporary files** — remove old ones from the temporary
  directory, sparing files still in use. The upgrade does not delete
  those already left behind, and a crash can still leave new ones.
- **Deployments** — restart PHP if workers start crashing after scripts
  change. `opcache.enable=0` avoids CVE-2026-150690 entirely, at a large
  cost in speed.
- **PHP-FPM status page** — do not open `status.html` until it is
  updated (CVE-2026-150387). **If you copied the file into a web
  directory, replace the copy yourself**; upgrading PHP does not.

**Application code**

- **MySQL** — select `utf8mb4` explicitly in the connection
  (CVE-2026-151070). If it has to stay on `gb18030`, use server-side
  prepared statements instead of escaping: `mysqli_prepare()`, or PDO with
  `PDO::ATTR_EMULATE_PREPARES` set to `false`. If PDO_MySQL was built
  against MySQL's own client library, that library needs an update too.
- **Database connections** — connect only to MySQL and Firebird servers
  you trust, over a protected network path (CVE-2026-151083,
  CVE-2026-151112). For MySQL, TLS with certificate verification stops
  others from posing as the server, but not a server that has itself been
  taken over.
- **Shell commands** — use the C locale or UTF-8 for both PHP and the
  shell, and start programs with an argument array instead of a command
  string (CVE-2026-128988, CVE-2026-150185). Keep request data out of the
  fifth argument of `mail()`, or fix that argument with
  `mail.force_extra_parameters`.
- **Input** — check the range of timestamps taken from requests
  (CVE-2026-150739), and load WSDL files only from a trusted source
  (CVE-2026-151055, CVE-2026-151056).
- **Sessions** — check the format of session IDs. Do not turn strict mode
  off to avoid CVE-2026-150728; it protects against a worse problem.

On FreeBSD and macOS the CVE-2026-128988 fix is less complete, because the
C library accepts more byte sequences as valid. Keep the shell and PHP on
the same character set there even after upgrading.

## Verification log

Every verdict in the table above is backed by a checkable source. This
log records which advisory, package index, or repository established each
fact, so that any row can be audited. Most readers never need it.

{{< details summary="Full verification log" >}}
#### Upstream

- **PHP releases** (via the [changelog][changelog], the release
  announcements, and the release tags in php-src):
  - The announcements call each release a security release.
  - The tarballs were published 2026-12-17 at 14:13 UTC, and `NEWS` in
    every tag is dated 17 December 2026.
  - All five changelog sections list the same 15 advisories.
- **PHP advisories** (via the GitHub REST API for `php/php-src`):
  - Each lists the affected versions as before 8.2.37, 8.3.38, 8.4.29,
    8.5.14, and 8.6.1 on the respective branch.
  - Each has a CVSS 4.0 score by PHP and none for CVSS 3.1.
- **PHP fix commits** (via the release tags):
  - Twelve commits per branch name their advisories in the subject;
    CVE-2026-128988 and CVE-2026-150185 share one.
  - CVE-2026-150691: "JIT: Reset func infos left by a killed compile",
    `3344cfc` on the 8.2 branch.
  - CVE-2026-150690: "Make OPcache hash entry publication and indirection
    atomic", `2871600` on the 8.2 branch.
- **PHP defaults** (via the INI tables in each tag's source):
  - `session.use_strict_mode` is 1 in 8.6 and 0 in the older branches.
  - `opcache.jit` defaults to `disable` from 8.4; before that the JIT is
    off because `opcache.jit_buffer_size` defaults to 0.
- **CVE records** (via the CVE Services API):
  - All 15 were published 2026-12-17 by the PHP CNA, with the same scores
    as the advisories.

#### Distributions

- **Debian** (via `scripts/debian-versions`, reading the security
  tracker and the package changelogs):
  - The default branch is `PHP_DEFAULT_VERSION` in each suite's
    `php-defaults`.
  - A row's verdict comes from the security tracker's entry for each CVE
    and the changelog of the version the suite ships.
  - sid's `php8.6` *Fixed since* is `first_seen` for the `debian`
    archive on snapshot.debian.org.
  - trixie's `php8.4` *Fixed since* is `first_seen` for the
    `debian-security` archive on snapshot.debian.org.
  - bookworm's `php8.2` *Fixed since* is `first_seen` for the
    `debian-security` archive on snapshot.debian.org.
  - `php8.4` left testing on 2026-12-23 and was removed from unstable on
    2026-12-30, per its package news on tracker.debian.org.
- **FreeBSD ports** (via `scripts/freebsd-ports-versions`, reading the
  ports tree):
  - Versions are the ones `pkg` prints, with `PORTREVISION` as `_N`.
  - The default branch is `PHP_DEFAULT` in `Mk/bsd.default-versions.mk`.
  - `lang/php82` was removed from `main` in `67f1d1c75107` ("Sunset"),
    dated 2026-12-31.
  - *Fixed since* on `main` is each branch's version-bump commit date;
    on `2026Q4` it is the MFH (merge from head) commit's own date.
  - The VuXML entry for all 15 (`vid 94a94cc4-fad1-11f1-abde-8447094a420f`)
    was added 2026-12-18, discovery dated 2026-12-17.
- **NixOS and nixpkgs** (via `scripts/nixpkgs-versions`, at the revision
  each channel publishes, and on `master`, `release-26.11`, and
  `release-26.05`):
  - Versions come from `pkgs/development/interpreters/php/default.nix`.
  - `php82` was removed from `master` on 2026-10-21, in merge
    `00e46e05`, and is absent from `release-26.11`.
  - The Apache module on NixOS is thread-safe: `services.httpd` asserts a
    ZTS build when `enablePHP` is set.
  - `master`'s *Fixed since* is each branch's bump commit date; `php86`
    `5ecfc77cd7d4`, `php85` `cf109a23bd94`, `php84` `437058a7e4d6`,
    `php83` `c41623606f3e`, all 2026-12-17.
  - `release-26.11`'s and `release-26.05`'s *Fixed since* is their
    single four-branch backport commit's date, `244f9b0dc61a` and
    `3a1518b83f36` respectively, both 2026-12-17.
  - `nixos-unstable`'s *First fixed*/*Fixed since* come from
    `scripts/nixos-first-shipped` at release
    `nixos-27.05pre1151249.cdaea047fcab`, found against the four
    `master` bump commits above.
  - `nixos-unstable-small`'s come from release
    `nixos-27.05pre1144218.cedfe51f8955`.
  - `nixos-26.11`'s come from release `nixos-26.11.2936.d33083e70a19`;
    `nixos-26.11-small`'s from `nixos-26.11.2916.244f9b0dc61a`.
  - `nixpkgs-26.11`'s come from release
    `nixpkgs-26.11pre1132467.ed6469a1edf6`, found against
    `244f9b0dc61a`.
  - `nixpkgs-unstable`'s come from release
    `nixpkgs-27.05pre1151133.c6886d43ba48`, found against the same
    `master` bump commits.
  - `nixos-26.05`'s come from release
    `nixos-26.05.16147.048a61b1bf7f`, found against `3a1518b83f36`.
  - `nixos-26.05-small`'s come from release
    `nixos-26.05.16096.c667bdf31309`, found against `3a1518b83f36`.
- **OpenBSD ports** (via `scripts/openbsd-ports-versions` for
  `-current`, and CVSweb and the package mirror for 8.0 `-stable`):
  - 8.0 `-stable` is the `OPENBSD_8_0` branch of each port's Makefile.
  - The `packages-stable` index shows when a build reaches the mirrors.
  - `lang/php/8.6` exists in the tree but is not built.
  - `-current`'s *Fixed since* is each port's `PHP_VERSION` bump commit
    date on `master`; 8.0 `-stable`'s is the rebuilt package's date in
    `packages-stable`. Both landed 2026-12-17.
- **pkgsrc** (via `scripts/pkgsrc-versions`, reading the repository):
  - Versions and the default branch come from `lang/php/phpversion.mk`,
    and `nbN` from each package's `PKGREVISION`, on `origin/trunk`,
    `origin/pkgsrc-2026Q4` and `origin/pkgsrc-2026Q3`.
  - `pkgsrc-current`'s *Fixed since* is each `PHPxx_VERSION` bump
    commit's date in `lang/php/phpversion.mk`, all 2026-12-17.
  - `origin/pkgsrc-2026Q4` was cut from `origin/trunk` at
    `3bea2b3ef121`, which contains all four of those bump commits and
    builds the identifiers in *First fixed*; its first own commit,
    `b2f8eccced0d`, is dated 2026-12-26.
  - `pkgsrc-2026Q3`'s *Fixed since* is each branch's pullup-ticket
    commit date in `lang/php/phpversion.mk` (tickets #7435–#7438), all
    2026-12-18.
{{< /details >}}

## References

| Source | URL |
|---|---|
| [PHP 8 ChangeLog][changelog] | <https://www.php.net/ChangeLog-8.php> |
| [php.net — release news, 17 December 2026][php-news] | <https://www.php.net/archive/2026.php#2026-12-17-1> |
| [PHP 8.6.1 release announcement][rel-861] | <https://www.php.net/releases/8_6_1.php> |
| [PHP 8.5.14 release announcement][rel-8514] | <https://www.php.net/releases/8_5_14.php> |
| [PHP 8.4.29 release announcement][rel-8429] | <https://www.php.net/releases/8_4_29.php> |
| [PHP 8.3.38 release announcement][rel-8338] | <https://www.php.net/releases/8_3_38.php> |
| [PHP 8.2.37 release announcement][rel-8237] | <https://www.php.net/releases/8_2_37.php> |
| [php-src security advisories][ghsa-index] | <https://github.com/php/php-src/security/advisories> |
| [PHP — supported versions][php-supported] | <https://www.php.net/supported-versions.php> |
| [Debian security tracker — `php8.6`][debian-php86] | <https://security-tracker.debian.org/tracker/source-package/php8.6> |
| [Debian security tracker — `php8.4`][debian-php84] | <https://security-tracker.debian.org/tracker/source-package/php8.4> |
| [Debian security tracker — `php8.2`][debian-php82] | <https://security-tracker.debian.org/tracker/source-package/php8.2> |
| [FreeBSD ports — `lang/php85` (FreshPorts)][freshports] | <https://www.freshports.org/lang/php85/> |
| [nixpkgs — PHP expressions][nixpkgs-php] | <https://github.com/NixOS/nixpkgs/blob/master/pkgs/development/interpreters/php/default.nix> |
| [OpenBSD ports — `lang/php` (CVSweb)][openbsd-php] | <https://cvsweb.openbsd.org/ports/lang/php/> |
| [pkgsrc — `lang/php/phpversion.mk` (GitHub mirror)][pkgsrc-php] | <https://github.com/NetBSD/pkgsrc/blob/trunk/lang/php/phpversion.mk> |
{.references}

[ghsa-2pc2]: https://github.com/php/php-src/security/advisories/GHSA-2pc2-jj6q-5rph
[ghsa-6mvj]: https://github.com/php/php-src/security/advisories/GHSA-6mvj-rw88-vq2q
[ghsa-q3c8]: https://github.com/php/php-src/security/advisories/GHSA-q3c8-9r63-7m6r
[ghsa-72xx]: https://github.com/php/php-src/security/advisories/GHSA-72xx-jh52-448m
[ghsa-8w5p]: https://github.com/php/php-src/security/advisories/GHSA-8w5p-3fr7-83xp
[ghsa-626f]: https://github.com/php/php-src/security/advisories/GHSA-626f-5vcj-8h2p
[ghsa-m3cg]: https://github.com/php/php-src/security/advisories/GHSA-m3cg-vcm6-v2vc
[ghsa-2cjx]: https://github.com/php/php-src/security/advisories/GHSA-2cjx-4p9f-p5vq
[ghsa-m3cq]: https://github.com/php/php-src/security/advisories/GHSA-m3cq-rxj5-32q9
[ghsa-2j6r]: https://github.com/php/php-src/security/advisories/GHSA-2j6r-mvv5-p6pf
[ghsa-588p]: https://github.com/php/php-src/security/advisories/GHSA-588p-2r25-9crr
[ghsa-jh9v]: https://github.com/php/php-src/security/advisories/GHSA-jh9v-8282-q3w8
[ghsa-846w]: https://github.com/php/php-src/security/advisories/GHSA-846w-7xwm-8x7c
[ghsa-8mvj]: https://github.com/php/php-src/security/advisories/GHSA-8mvj-9vcm-2r68
[ghsa-q8fm]: https://github.com/php/php-src/security/advisories/GHSA-q8fm-p8fx-h6r6
[changelog]: https://www.php.net/ChangeLog-8.php
[php-news]: https://www.php.net/archive/2026.php#2026-12-17-1
[rel-861]: https://www.php.net/releases/8_6_1.php
[rel-8514]: https://www.php.net/releases/8_5_14.php
[rel-8429]: https://www.php.net/releases/8_4_29.php
[rel-8338]: https://www.php.net/releases/8_3_38.php
[rel-8237]: https://www.php.net/releases/8_2_37.php
[ghsa-index]: https://github.com/php/php-src/security/advisories
[php-supported]: https://www.php.net/supported-versions.php
[debian-php86]: https://security-tracker.debian.org/tracker/source-package/php8.6
[debian-php84]: https://security-tracker.debian.org/tracker/source-package/php8.4
[debian-php82]: https://security-tracker.debian.org/tracker/source-package/php8.2
[freshports]: https://www.freshports.org/lang/php85/
[nixpkgs-php]: https://github.com/NixOS/nixpkgs/blob/master/pkgs/development/interpreters/php/default.nix
[openbsd-php]: https://cvsweb.openbsd.org/ports/lang/php/
[pkgsrc-php]: https://github.com/NetBSD/pkgsrc/blob/trunk/lang/php/phpversion.mk
