cask "ptolemy" do
  # The asset's version and the tag it is released under (1.0b6 and v1.0-beta6).
  version "1.0b6,1.0-beta6"
  sha256 "34de737160951cc617fea0c262a83822344390d81ee542d4812e9c6f6096b413"

  url "https://github.com/dadanobel/ptolemy/releases/download/v#{version.csv.second}/Ptolemy-#{version.csv.first}.zip"
  name "Ptolemy"
  desc "PowerPC Macintosh emulator"
  homepage "https://github.com/dadanobel/ptolemy"

  # Every release so far is marked as a pre-release.
  livecheck do
    url :url
    regex(/^Ptolemy[._-]v?(\d+(?:\.\d+)+(?:[a-z]+\d+)?)\.zip$/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]

        version = release["assets"]&.filter_map { |asset| asset["name"]&.[](regex, 1) }&.first
        tag = release["tag_name"]&.delete_prefix("v")
        next if version.blank? || tag.blank?

        "#{version},#{tag}"
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Ptolemy.app"

  # Upstream builds are ad-hoc signed and not notarized, so Gatekeeper
  # refuses to launch the app while it carries the quarantine attribute.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Ptolemy.app"]
  end

  uninstall quit: "org.ptolemy.experimental"

  # Application Support holds the machines and their disks, unless another
  # machines folder was chosen in the app.
  zap trash: [
    "~/Library/Application Support/Ptolemy",
    "~/Library/Preferences/org.ptolemy.experimental.plist",
    "~/Library/Saved Application State/org.ptolemy.experimental.savedState",
  ]
end
