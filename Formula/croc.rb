class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.6.9.tar.gz"
  sha256 "ddb929d6c95c4ca49b250f6f03c9ff4c95b8adb1e44ae8d9430363f5e4cf5235"
  license "MIT"
  head "https://github.com/schollz/croc.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "a76f796bee22e9ca8a3ecd9d42482ef5b8d3e23b1b7533279fdf1c5b26844449"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "e0beec0b969f1e4324697f0a4262b67f2fe848da647292e2b75d22d50a006476"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "f00496c4004e0808dbc6f4638edeb3d98c5093ccd5139764f41c04718056e97c"
    sha256 cellar: :any,                 x86_64_linux: "5c5258da9e010ad603c3b4e1af1bb1ed81f7c34f18be999b6094b8b21c1750ce"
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
