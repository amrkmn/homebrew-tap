class Distrobox < Formula
  desc "Use any Linux distribution inside your terminal"
  homepage "https://distrobox.it"
  url "https://github.com/89luca89/distrobox/archive/refs/tags/2.0.1.tar.gz"
  sha256 "5ada51420b326985bc16f99a1f3c6bd887a03f20ba203d7cb12d9baca3b8dbff"
  license "GPL-3.0-only"
  head "https://github.com/89luca89/distrobox.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "e854897b021b9f15ac08593f84793d5701eaecdfac17cde438be9ffd9133188a"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "67ef90e46f1e574b7d2cd5133398d510869f47adf494a85261e7952eadd2f156"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "bdfc3ddbc0451bec5c106855266c38f2ac36f07c2d8327e47bfacf2960063e2d"
  end

  depends_on "go" => :build
  depends_on :linux

  def install
    args = %W[
      PREFIX=#{prefix}
      BINDIR=#{bin}
      MANDIR=#{man1}
      BASHCOMPDIR=#{bash_completion}
      ZSHCOMPDIR=#{zsh_completion}
      ICONDIR=#{share}/icons/hicolor
    ]
    args << "VERSION=#{version}" unless build.head?
    system "make", "install", *args
  end

  def caveats
    <<~EOS
      Distrobox requires one of podman or docker. Do
        brew install podman
      or consult the documentation for details.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/distrobox --version")
    system bin/"distrobox-create", "--dry-run"
  end
end
