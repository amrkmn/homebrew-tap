class Rustic < Formula
  desc "Fast, encrypted, and deduplicated backups powered by Rust"
  homepage "https://rustic.cli.rs"
  url "https://github.com/rustic-rs/rustic/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "acf94079c95436066ebbb2a2626c1535aa6470cbc32c2f7ec82c44de70fa616b"
  license "Apache-2.0"
  head "https://github.com/rustic-rs/rustic.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "688283fdc393e36e0ad17a9f8e2c0e02b07d62c885c6a67a1db6d4314fae3975"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "4db900c4624ccb9e201ad079f14b4241cdf98eff9648f5b896d16e6afb7b97ed"
    sha256 cellar: :any,                 arm64_linux:  "97f589ecfe068339a670bd184f23e155fee406d68ed406cde0857e9200e30815"
    sha256 cellar: :any,                 x86_64_linux: "fa85d2a7eb896857a6b909f0c3ef91c75bd70dc51dfb5c34734444768c1a4203"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rustic", "completions")
  end

  test do
    mkdir testpath/"rustic_repo"
    ENV["RUSTIC_REPOSITORY"] = testpath/"rustic_repo"
    ENV["RUSTIC_PASSWORD"] = "test"

    (testpath/"testfile").write("test test test")

    system bin/"rustic", "init"
    system bin/"rustic", "backup", "testfile"

    system bin/"rustic", "restore", "latest:testfile", testpath/"testfile_restore"
    assert compare_file testpath/"testfile", testpath/"testfile_restore"
  end
end
