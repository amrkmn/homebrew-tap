class Distrobox < Formula
  desc "Use any Linux distribution inside your terminal"
  homepage "https://distrobox.it"
  url "https://github.com/89luca89/distrobox/archive/refs/tags/2.0.0.tar.gz"
  sha256 "8961851ab75f760dd64486f474d192758922ba6087bc3abf57b6cc7e356fd75a"
  license "GPL-3.0-only"
  revision 1
  head "https://github.com/89luca89/distrobox.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "3d645e24d18a04d4ed726ac1f0c24e924bf88e589baf02cfc34531dca6964f4d"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "ade40749ce6ae6a267d546b4f45ad0bbbb87e187f4101d5f13e22cfe575b91db"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "de5a4d921088e3e11bd6ad65a3a319bc170248e701e48cc096db61177c2d4b8d"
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
