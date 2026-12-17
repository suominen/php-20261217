SITE := site
DEST := haig:/php-20261217/
SSH_IDENTITY := $(HOME)/.ssh/id-kimmo-cloud-htdocs

BANNER_SVG := $(SITE)/assets/php-20261217-tracker.svg
BANNER_PNG := $(SITE)/static/php-20261217-tracker.png

.PHONY: build dist banner check check-live

# Rasterise the social-media / OpenGraph banner from its SVG source.
# The PNG is committed, so this — and the resvg + banner-fonts
# (Roboto, Liberation Mono) dependency — is only needed after
# editing the SVG.
banner:
	resvg $(BANNER_SVG) $(BANNER_PNG)

build:
	cd $(SITE) && hugo --minify --gc --cleanDestinationDir

dist: build
	rsync -avz --delete --chmod=Da+rx,Fa+r -e 'ssh -i $(SSH_IDENTITY) -o IdentitiesOnly=yes' $(SITE)/public/ $(DEST)

# Run the helper-script tests under scripts/.
check:
	python3 -m unittest discover -s tests

# The same, plus the tests that read the network: a package tracker's
# debian-versions and nixpkgs-versions run with their shipped
# defaults (tests/test_shipped_defaults.py).
check-live:
	TRACKER_LIVE=1 python3 -m unittest discover -s tests
