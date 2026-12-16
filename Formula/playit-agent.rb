class PlayitAgent < Formula
  desc "Secure tunnel client to expose local servers via Playit.gg"
  homepage "https://github.com/playit-cloud/playit-agent"
  url "https://github.com/playit-cloud/playit-agent/archive/refs/tags/v2.1.1.tar.gz"
  sha256 "ec20abea25c0c8ccf40595802281351e6d6002ca8cb7cff0fc9ef0eddf852ed1"
  license "BSD-2-Clause"
  head "https://github.com/playit-cloud/playit-agent.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "0ad7d465886940a3e706a9cf5926a5f2b59c9364e8a26d8c6ddde08b6e41ef00"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "fea898c37881184045ad54290a86c90b4c7ecca8f0429307560ce13f311b6dae"
    sha256 cellar: :any,                 arm64_linux:  "ce24f948f9697be323821b207800e16a9c0a4bfb9c4f8af8b7d32c7e92cb091e"
    sha256 cellar: :any,                 x86_64_linux: "8b28eb05201141c9d5eee6c096f4b3b3af878bcccc12617d7eb9b465dd04d507"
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
