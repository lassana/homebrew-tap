cask "tailtalk" do
  version "0.15.0"
  sha256 "10d2843968dfc48c9fc24558c77e549476fef74a69d441270b54524487546e1f"

  url "https://github.com/FeralFirmware/TailTalk/releases/download/#{version}/TailTalk_#{version}_universal.dmg"
  name "TailTalk"
  desc "AppleTalk file and printer sharing for vintage computers"
  homepage "https://github.com/FeralFirmware/TailTalk"

  # The repository also releases firmware under other tags (inktalk-0.2.0).
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on :macos

  app "TailTalk.app"

  uninstall quit: "com.tailtalk.app"

  zap trash: [
    "~/Library/Application Support/TailTalk",
    "~/Library/Logs/TailTalk",
    "~/Library/Saved Application State/com.tailtalk.app.savedState",
  ]
end
