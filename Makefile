APP         = SafariRedirect
BUNDLE      = $(APP).app
CONTENTS    = $(BUNDLE)/Contents
MACOS       = $(CONTENTS)/MacOS
INSTALL_DIR = $(HOME)/Applications

URL = https://www.google.com

.PHONY: all clean install uninstall test-invoke

all: $(BUNDLE)

$(BUNDLE): $(shell find Sources -name '*.swift') Resources/Info.plist Package.swift
	swift build -c release
	@rm -rf "$(BUNDLE)"
	@mkdir -p "$(MACOS)"
	@cp "$$(swift build -c release --show-bin-path)/$(APP)" "$(MACOS)/$(APP)"
	@cp Resources/Info.plist "$(CONTENTS)/Info.plist"
	@mkdir -p "$(CONTENTS)/Resources"
	@cp Resources/AppIcon.icns "$(CONTENTS)/Resources/AppIcon.icns"
	@codesign --force --sign - "$(BUNDLE)"
	@echo "→ Built $(BUNDLE)"

install: $(BUNDLE)
	@mkdir -p "$(INSTALL_DIR)"
	@rm -rf "$(INSTALL_DIR)/$(BUNDLE)"
	@cp -r "$(BUNDLE)" "$(INSTALL_DIR)/"
	@echo "→ Installed $(INSTALL_DIR)/$(BUNDLE)"
	-@killall $(APP) 2>/dev/null; true
	@echo "→ Old process killed (if running)"
	@open "$(INSTALL_DIR)/$(BUNDLE)"
	@echo "→ Launched fresh instance"

uninstall:
	-@killall $(APP) 2>/dev/null; true
	@open "$(INSTALL_DIR)/$(BUNDLE)" --args --uninstall
	@sleep 1
	@rm -rf "$(INSTALL_DIR)/$(BUNDLE)"
	@echo "→ Removed $(INSTALL_DIR)/$(BUNDLE)"

test-invoke: $(BUNDLE)
	open -a "$(BUNDLE)" "$(URL)"

clean:
	@rm -rf .build "$(BUNDLE)"
