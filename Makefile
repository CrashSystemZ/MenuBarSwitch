# `make app` signs ad hoc. For a release, pass a Developer ID identity and a notarytool keychain profile:
#   make release IDENTITY="Developer ID Application: Name (TEAMID)" NOTARY_PROFILE=profile
IDENTITY ?= -
APP := build/MenuBarSwitch.app
DMG := build/MenuBarSwitch.dmg

.PHONY: app test dmg release clean

app:
	swift build -c release
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp "$$(swift build -c release --show-bin-path)/MenuBarSwitch" $(APP)/Contents/MacOS/
	cp Resources/Info.plist $(APP)/Contents/
	xcrun actool Resources/AppIcon.icon --compile $(APP)/Contents/Resources --app-icon AppIcon \
		--platform macosx --minimum-deployment-target 26.0 --output-partial-info-plist build/icon.plist \
		--warnings --errors > /dev/null
	codesign --force --options runtime $(if $(filter -,$(IDENTITY)),,--timestamp) --sign "$(IDENTITY)" $(APP)

test:
	swift test

dmg: app
	rm -rf build/dmg $(DMG)
	mkdir build/dmg
	cp -R $(APP) build/dmg/
	ln -s /Applications build/dmg/Applications
	hdiutil create -quiet -volname MenuBarSwitch -srcfolder build/dmg -format UDZO $(DMG)
	rm -rf build/dmg
	codesign --force $(if $(filter -,$(IDENTITY)),,--timestamp) --sign "$(IDENTITY)" $(DMG)

release: dmg
	xcrun notarytool submit $(DMG) --keychain-profile "$(NOTARY_PROFILE)" --wait
	xcrun stapler staple $(DMG)

clean:
	rm -rf .build build
