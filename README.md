# PHP 2026-12-17 security releases — tracking site

Source for the **PHP 2026-12-17** patch-status tracker: a single-page site
recording which distributions have shipped a fix for
the 15 vulnerabilities fixed in PHP 8.6.1, 8.5.14, 8.4.29, 8.3.38, and
8.2.37.

## Where the facts live

Everything about the bug — CVE IDs, affected and fixed versions, upstream
fix commits, discovery and disclosure credit, and current per-distribution
patch status — belongs to the tracker page, not to this README:

- **Rendered:** <https://kimmo.cloud/php-20261217/>
- **Source:** [`site/content/_index.md`](site/content/_index.md)

Edit that file; everything else in this repo is build infrastructure.

None of it is restated here on purpose.  The tracker page is revised as
CVEs are assigned and distributions ship fixes — twice daily by the
auto-update agent while the tracker is active — so any copy kept in this
README would silently rot.  Resist re-adding a summary.

Deployment plan and current setup state live in [`WEBSITE.md`](WEBSITE.md).

## Local development

Requires Hugo ≥ 0.146.0 (the standard edition suffices: no Sass or image
processing in this site) and Go (for Hugo Modules to fetch the PaperMod
theme).

```sh
nix develop          # dev shell: hugo, go, resvg + fonts, and every lookup tool
cd site
hugo server          # local preview at http://localhost:1313/php-20261217/
```

If you use [direnv](https://direnv.net/), `direnv allow` once and the dev
shell auto-activates whenever you `cd` into the repo.

## Build and publish

```sh
make build       # local build into site/public/
make dist        # build, then rsync to haig:/php-20261217/
make banner      # re-rasterise the social banner SVG → PNG (needs resvg + the banner fonts)
make check       # run the helper-script tests in tests/
make check-live  # the same, plus the tests that read the network
```

`make dist` runs `make build` first. `make banner` is only needed after
editing `site/assets/php-20261217-tracker.svg`; the rendered PNG is committed.

## License

[CC BY 4.0](LICENSE) — share and adapt with attribution.
