class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.2.tar.gz"
  sha256 "c1da05749622cc3fdf9a16f793c2714fb23ce6faf8eef13607bb69b7770996d6"
  license "MIT"
  head "https://github.com/schollz/croc.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "2b8ac260310d49c969172d763d57784c2028cbbaad7820457ae1bad15ce34457"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "b7f6a01f62785e1bd749b1ba8c5a76bc825f909c16f7dec53e2493574ccab846"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "90573fa490098bd38d0bd6de3996674183bcf797ee4807e25004f2368d61e1e5"
    sha256 cellar: :any,                 x86_64_linux: "ec9b93011ae2c932796825f28c7f41d486a74144ae7448c55b3742ef22b96b4b"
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
