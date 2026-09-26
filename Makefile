INFO_DIR := elisp/info

# Default for a new install: build the manual, then link the dotfiles.
all: info stow

stow:
	stow --dotfiles .

test:
	stow -n --dotfiles .

clean:
	stow -D --dotfiles .

# Build the Zettelkasten Info manual from its Org source.  Only rebuilds
# when the source is newer than the generated manual.
info: $(INFO_DIR)/dir

$(INFO_DIR)/zettelkasten.info: $(INFO_DIR)/zettelkasten.org
	emacs -Q --batch $< \
	  --eval "(progn (require 'ox-texinfo) (org-texinfo-export-to-info))"
	rm -f $(INFO_DIR)/zettelkasten.texi

$(INFO_DIR)/dir: $(INFO_DIR)/zettelkasten.info
	rm -f $@
	install-info --dir-file=$@ $<

# Remove the generated manual files.
clean-info:
	rm -f $(INFO_DIR)/dir $(INFO_DIR)/zettelkasten.info $(INFO_DIR)/zettelkasten.texi

.PHONY: all stow test clean info clean-info
