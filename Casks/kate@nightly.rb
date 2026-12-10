cask "kate@nightly" do
  version "13166"
  sha256 "1cafac53605f2b6df038e379642d86cf055e8bc2c8934bb6f945ee18cfbf571e"

  # Upstream only keeps the latest build, so this URL stops working as soon as
  # a newer one is published and until the cask is bumped.
  url "https://cdn.kde.org/ci-builds/utilities/kate/master/macos-arm64/kate-master-#{version}-macos-clang-arm64.dmg"
  name "Kate"
  desc "Multi-document editor by KDE (builds of the master branch)"
  homepage "https://kate-editor.org/"

  livecheck do
    url "https://cdn.kde.org/ci-builds/utilities/kate/master/macos-arm64/"
    regex(/href=.*?kate-master[._-]v?(\d+)[._-]macos-clang-arm64\.dmg/i)
  end

  conflicts_with cask: "kate"
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "kate.app"
  command_wrapper "kate",
                  executable: "#{appdir}/Kate.app/Contents/MacOS/kate"

  # Builds of the master branch are signed but not notarized, so Gatekeeper
  # refuses to launch the app while it carries the quarantine attribute.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/kate.app"]
  end

  uninstall quit: "org.kde.Kate"

  zap trash: [
    "~/Library/Application Support/kate",
    "~/Library/Caches/kate",
    "~/Library/Preferences/kate*",
    "~/Library/Preferences/org.kde.kate.plist",
    "~/Library/Preferences/State/katestaterc",
    "~/Library/Preferences/State/UserFeedback.org.kde.kate",
    "~/Library/Saved Application State/org.kde.kate.savedState",
  ]
end
