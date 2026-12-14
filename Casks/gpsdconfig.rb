cask "gpsdconfig" do
  version "1.2.1"
  sha256 "afae75fe1076a68b7e0386ab7720b0055b354ba14376dece44b30bf9446bbfd5"

  url "https://www.whatroute.net/software/gpsdconfig-#{version}.zip"
  name "GPSDConfig"
  desc "Configure, launch and monitor gpsd"
  homepage "https://whatroute.net/gpsdconfig.html"

  livecheck do
    url "https://www.whatroute.net/gpsdconfigappcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on formula: "gpsd"
  depends_on macos: :sonoma

  app "GPSDConfig.app"

  uninstall launchctl: [
              "net.whatroute.gpsdhelper",
              "net.whatroute.gpsdstart",
            ],
            quit:      "net.whatroute.GPSDConfig",
            delete:    "/Library/Application Support/GPSDConfig"

  zap trash: [
    "~/Library/Caches/net.whatroute.GPSDConfig",
    "~/Library/HTTPStorages/net.whatroute.GPSDConfig",
    "~/Library/Preferences/net.whatroute.GPSDConfig.plist",
    "~/Library/Saved Application State/net.whatroute.GPSDConfig.savedState",
  ]
end
