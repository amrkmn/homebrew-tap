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
    manifest_sha256 "fda636e827903e452ceb8a8a5dbd961f1798051143e2ee60d69e33824a9316f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "04cf91e7203c7c417281c8ed93283640f978d70d69537726b37659ef54691c06"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "98563026085b3b6925f35931e08a6345ba16a4a4f4cde77a40f6655600729f54"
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
