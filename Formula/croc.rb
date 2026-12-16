class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.4.tar.gz"
  sha256 "e27a943811ced886d652a52682f41816cc02d13a2b6c9fe7eb94fdb2f9f1e440"
  license "MIT"
  head "https://github.com/schollz/croc.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "1e4ed58c49ba0be0f0ad5c3f6b545f7c7ebc5699e68dba3220fc5cfebb2e8b1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "198dba40d8bf23bdd8d71032cd8a7e58066358aaaca28abc861b80ecdfb1b35d"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "5017bfa0c576acb1641b6b52403565207900f8f44b9a9e27f6597a32d403ac0d"
    sha256 cellar: :any,                 x86_64_linux: "14a5efb5d053aae8d944f6d2aa1c4a46b19e14c7b6fb4fdc474cf69a32db0ff7"
  end

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args
  end

  test do
    # As of https://github.com/schollz/croc/pull/701 an alternate method is used to provide the secret code
    ENV["CROC_SECRET"] = "homebrew-test"

    ports = [free_port, free_port]

    require "pty"
    pid = PTY.spawn(bin/"croc", "relay", "--ports", ports.join(",")).last
    sleep 3

    pid_send = PTY.spawn(bin/"croc", "--relay=localhost:#{ports.first}", "send",
                                     "--no-local", "--text=mytext", "--transfers=1").last
    sleep 3

    output = shell_output("#{bin}/croc --relay localhost:#{ports.first} --overwrite --yes")
    assert_match "mytext", output
  ensure
    Process.kill("TERM", pid_send)
    Process.kill("TERM", pid)
    Process.wait(pid_send)
    Process.wait(pid)
  end
end
