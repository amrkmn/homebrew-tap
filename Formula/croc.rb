class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.2.tar.gz"
  sha256 "c1da05749622cc3fdf9a16f793c2714fb23ce6faf8eef13607bb69b7770996d6"
  license "MIT"
  head "https://github.com/schollz/croc.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "23decc1b056b8888d7cf67298a58e25883edc401a32af43bbd69319812e7d25d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "49b9d9c79c806a18de17f6744f7e3a56da562ee4a6e5604fedbb384e915887b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "dc6d85fc4d4a4a5b12d5662c75f0f73643a80dca3e89a76d059162c1a5fec617"
    sha256 cellar: :any,                 x86_64_linux: "18719c24fb400fac12e71ef8bb06a463502ca28e1bfe2fa652ebf5b8776ca1c2"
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
