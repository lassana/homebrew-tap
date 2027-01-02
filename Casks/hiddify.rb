cask "hiddify" do
  version "6.5.0"
  sha256 "988029ba998065bd16a5368001c3095401f50df9cde72aba6032dbebffb56a4a"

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
