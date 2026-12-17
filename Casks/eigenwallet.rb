cask "eigenwallet" do
  version "5.1.0"
  sha256 "dcc76be385e7b17b3aae5743311d3908ac117cb0c2de26a902a52aeea5e56e6e"

  url "https://github.com/eigenwallet/core/releases/download/#{version}/eigenwallet_#{version}_aarch64.dmg"
  name "eigenwallet"
  desc "Monero wallet with Bitcoin to Monero atomic swaps"
  homepage "https://eigenwallet.org/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on :macos

  app "eigenwallet.app"

  uninstall quit: "net.unstoppableswap.gui"

  # The wallets and the state of swaps in ~/Library/Application Support
  # (eigenwallet, eigenwallet-testnet, xmr-btc-swap) are deliberately kept.
  zap trash: [
    "~/Library/Caches/net.unstoppableswap.gui",
    "~/Library/Preferences/net.unstoppableswap.gui.plist",
    "~/Library/Saved Application State/net.unstoppableswap.gui.savedState",
    "~/Library/WebKit/net.unstoppableswap.gui",
  ]
end
