cask "hiddify" do
  version "6.4.0"
  sha256 "b2d8536fc79d781a5a833831f0c3a9ed13aabd3847f3ce86d02656361833cf47"

  url "https://github.com/hiddify/hiddify-app/releases/download/v#{version}/Hiddify-MacOS.dmg"
  name "Hiddify"
  desc "Multi-protocol proxy client based on sing-box"
  homepage "https://hiddify.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app "Hiddify.app"

  # Upstream builds are ad-hoc signed and not notarized, so Gatekeeper
  # refuses to launch the app while it carries the quarantine attribute.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Hiddify.app"]
  end

  uninstall quit: "apple.hiddify.com"

  zap trash: [
    "~/Library/Application Support/apple.hiddify.com",
    "~/Library/Preferences/apple.hiddify.com.plist",
  ]
end
