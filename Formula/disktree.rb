class Disktree < Formula
  desc "Treemap of disk usage for finding, marking, and removing files"
  homepage "https://github.com/tobi/disktree"
  url "https://github.com/tobi/disktree/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "b7a3c173dd7e95f5258eaddb146dd8503e97c171e5318baa9962eabf8ee64913"
  license "MIT"
  head "https://github.com/tobi/disktree.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "ddfb544d1541c63aad2b9e90250eb5262b9b1d8d14301ba1b71fc1715fb1bac2"
    sha256 cellar: :any, arm64_linux:  "f1e4e8cea660deba4f9bb3133f101782009a027e9cc0beb2454c288f204df8c1"
    sha256 cellar: :any, x86_64_linux: "5ee222af4abd674b9835c3b6f845dc1f4426fdf80845c17cdee03f33430e9f98"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "vulkan-headers" => :build
  depends_on "alsa-lib"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "libx11"
  depends_on "libxcb"
  depends_on "libxkbcommon"
  depends_on :linux
  depends_on "openssl@3"
  depends_on "vulkan-loader"
  depends_on "wayland"
  depends_on "zstd"

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/disktree-app")

    (share/"icons/hicolor/scalable/apps").install "assets/disktree.svg"

    desktop = (buildpath/"packaging/disktree.desktop.in").read
    desktop.gsub!("@BINDIR@", opt_bin.to_s)
    desktop.gsub!("@VERSION@", version.to_s)
    (share/"applications/disktree.desktop").write desktop
  end

  def caveats
    <<~EOS
      If the disktree icon does not appear in your launcher or taskbar, refresh the icon cache:
        gtk-update-icon-cache -f -t #{HOMEBREW_PREFIX}/share/icons/hicolor
      On KDE Plasma, you may also need to run:
        systemctl --user restart plasma-plasmashell.service
    EOS
  end

  test do
    assert_match "usage: disktree", shell_output("#{bin}/disktree --help")
  end
end
