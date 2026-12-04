class Surge < Formula
  desc "Blazing fast TUI download manager built in Go for power users"
  homepage "https://github.com/SurgeDM/Surge"
  url "https://github.com/SurgeDM/Surge/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "94e7dba82edd832bdcf3811ccf9d78a4c8f6fdb1a600f96bf2598d70c1bb348e"
  license "MIT"
  head "https://github.com/SurgeDM/Surge.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "c29c37cb6552147d2cc09c3360ae0858f3f2ee27b2d2a44716fa40073b29c0f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "78bf6b708e21cb0244ca79b8ee8264c1ebee760576698e3900e61fff0258eec2"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "83cfce140d2618458810e284009fa7deaf838ce384d42ed743cf7f9241a55ab4"
    sha256 cellar: :any,                 x86_64_linux: "059494312fe381c7467babbb96bc3b5006def38b2e6fe857d068d9fe016bf58c"
  end

  depends_on "go" => :build

  def install
    ldflags = %W[
      -s -w
      -X github.com/SurgeDM/Surge/cmd.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    ENV["HOME"] = testpath

    assert_match "v#{version}", shell_output("#{bin}/surge --version")
    assert_match "TUI download manager", shell_output("#{bin}/surge --help")
    assert_match "NOT running", shell_output("#{bin}/surge server status")
    assert_match "No downloads found", shell_output("#{bin}/surge ls")
  end
end
