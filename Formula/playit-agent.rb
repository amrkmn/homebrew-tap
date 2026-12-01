class PlayitAgent < Formula
  desc "Secure tunnel client to expose local servers via Playit.gg"
  homepage "https://github.com/playit-cloud/playit-agent"
  url "https://github.com/playit-cloud/playit-agent/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "c3b1a58c638dc4a67be338418cb117b9ae28d9e9e94d7be1e943969170fce765"
  license "BSD-2-Clause"
  head "https://github.com/playit-cloud/playit-agent.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "e85888a545c3ef910b4fdb767b5f3ffeccf3e75c0068af3982715a36ccac8b81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "9be7b475448e6226a13b5fca84dc7eec12cae83af62db602767eb0b5a5a4bd8b"
    sha256 cellar: :any,                 arm64_linux:  "25c5f5e459367c3389cc35e29e56423c72c1ae8fa60f8655f2646b81b4544cef"
    sha256 cellar: :any,                 x86_64_linux: "7a19807e81173be7e4493dadd256bcbf3e0dec35d0544f7852820a2241a9b8c8"
  end

  depends_on "rust" => :build

  def install
    # Patch compiled-in default: /run/playit/playitd.sock → #{var}/run/playit/playitd.sock
    inreplace "packages/playit-ipc/src/paths.rs", "/run/playit/playitd.sock", "#{var}/run/playit/playitd.sock"

    system "cargo", "install", *std_cargo_args(path: "packages/playit-cli")
    system "cargo", "install", *std_cargo_args(path: "packages/playitd")
    bin.install_symlink "playit-cli" => "playit"
  end

  service do
    run [opt_bin/"playitd",
         "--secret-path", etc/"playit/playit.toml",
         "--log-path", var/"log/playitd.log"]
    run_type :immediate
    keep_alive true
    log_path var/"log/playitd.log"
    error_log_path var/"log/playitd.error.log"
    working_dir var
  end

  def caveats
    <<~EOS
      To start the playit daemon:
        brew services start #{name}
      After the service is running, run:
        #{opt_bin}/playit setup
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/playit version")
  end
end
