class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.4.tar.gz"
  sha256 "e27a943811ced886d652a52682f41816cc02d13a2b6c9fe7eb94fdb2f9f1e440"
  license "MIT"
  head "https://github.com/schollz/croc.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "0b2a35c0ddd37bcf809d48ef111a36477a5bed72d10350d4baa1872e8feaa7be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "a9d25d6e8ef9227a9a1226be20c0cc45fc3d8032bfd2e2b47959d0e0836b8994"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "18f024bf3fbec5a2452f70e5cdea2a22d75c3a8d620a9856aa1fb49f2274955e"
    sha256 cellar: :any,                 x86_64_linux: "7673adb00e1e55c133f9e775711c8a87061a1c4c27776165d3f82572257e5cca"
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
