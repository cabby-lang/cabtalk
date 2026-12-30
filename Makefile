# Cabtalk: a Latin conversation companion, in Cabby.
#
#   make            cabtalk, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): Latin's elision, what you
#                   know, and its window run by a script with no screen,
#                   talking with a pretend companion (and a pretend Gemini)
#   make apk        cabtalk.apk, the Android app (Cabby's android/README.md
#                   says what that needs)
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.130.0 or newer (whisper.cpp quicker). To hear and speak: espeak-ng (its Latin
# voice), and whisper.cpp with a model that knows Latin (Cabby's speech
# library says how).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabtalk

cabtalk: $(SOURCES)
	$(CABBY) -c src/cabtalk.cby -o $@

apk: cabtalk.apk

cabtalk.apk: $(SOURCES)
	$(CABBY) -c src/cabtalk.cby --android --app-name Cabtalk --app-id org.cabby.cabtalk -o $@

check:
	$(CABBY) --check src/cabtalk.cby
	$(CABBY) --style src/cabtalk.cby $(filter-out src/cabtalk.cby,$(SOURCES))

test: cabtalk
	tests/run.sh ./cabtalk

install: cabtalk
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabtalk $(DESTDIR)$(PREFIX)/bin/cabtalk
	install -m 644 cabtalk.desktop $(DESTDIR)$(PREFIX)/share/applications/cabtalk.desktop
	install -m 644 data/cabtalk.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabtalk.svg

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabtalk $(DESTDIR)$(PREFIX)/share/applications/cabtalk.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabtalk.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabtalk cabtalk.apk
	rm -rf shots

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabtalk cabtalk.apk: $(CABBY_BUILT)
