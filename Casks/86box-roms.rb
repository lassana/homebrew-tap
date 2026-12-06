cask "86box-roms" do
  version "6.0"
  sha256 "38fccaf4a7b48e581ccdfee2dc3cc0545e7d3a778bc25611e902a117eec571e6"

  url "https://github.com/86Box/roms/archive/refs/tags/v#{version}.tar.gz"
  name "86Box ROMs"
  desc "ROM set for the 86Box emulator"
  homepage "https://github.com/86Box/roms"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on cask: "86box"

  artifact "roms-#{version}", target: "~/Library/Application Support/net.86box.86Box/roms"

  # The 86box cask creates an empty roms directory, which would otherwise be
  # reported as a conflicting artifact. rmdir leaves a populated one alone.
  # Steps run with a sandboxed HOME, hence the spelled-out home directory.
  preflight_steps do
    if_path_exists "Library/Application Support/net.86box.86Box/roms", base: :home do
      run "/bin/rmdir",
          args:           ["/Users/{{user}}/Library/Application Support/net.86box.86Box/roms"],
          writable_paths: ["Library/Application Support/net.86box.86Box"],
          writable_base:  :home,
          must_succeed:   false,
          print_stderr:   false
    end
  end
end
