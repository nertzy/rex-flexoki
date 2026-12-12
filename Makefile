PI_CODING_AGENT_DIR ?= $(HOME)/.pi/agent

.PHONY: help previews install install-pi check check-themes check-glow check-import
help:
	@echo 'make install     Import both palettes into the open Rex Mac app.'
	@echo 'make install-pi  Copy the optional pi themes to $(PI_CODING_AGENT_DIR)/themes.'
	@echo 'make check       Check theme roles, terminal palettes and contrast.'
	@echo 'make previews    Regenerate the light and dark screenshots.'

previews: check-themes
	@node script/previews.mjs

install:
	@bash script/import-rex.sh

install-pi:
	@mkdir -p "$(PI_CODING_AGENT_DIR)/themes"
	@for file in pi/*.json; do \
	  target="$(PI_CODING_AGENT_DIR)/themes/$${file##*/}"; \
	  if test -e "$$target" && ! cmp -s "$$file" "$$target"; then \
	    echo "Existing theme differs: $$target. Back it up and remove it to replace it." >&2; exit 1; \
	  fi; \
	done
	@cp pi/*.json "$(PI_CODING_AGENT_DIR)/themes/"

check: check-themes check-import
	@if command -v glow >/dev/null 2>&1; then $(MAKE) check-glow; else echo 'Glow not installed; skipping renderer check.'; fi

check-themes:
	@bash test/themes.sh

check-glow:
	@bash test/glow.sh

check-import:
	@bash test/import-rex.sh
