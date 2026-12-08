class Avr < Formula
  desc "Avrea command-line client"
  homepage "https://avrea.com/"
  url "https://github.com/avrea-com/cli/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "ac2a2b29dd800871e935c7d808f2cd1e8ea7dd89127e2f1605412abc749c4b70"
  license "Apache-2.0"
  head "https://github.com/avrea-com/cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "5010945bd0e563be58344bd6e7e418bad1a12158ecc1502c583770fceb6bc6c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "5aa7ea7fc7828e0f409ea0ead6956f8d2e160f9ca285a7099a06a437f50321e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "4fdc757ab3779f8ec4fa0567ca688307c1210590c5a9084c91484ee4d316ecfb"
    sha256 cellar: :any,                 x86_64_linux: "0bb34cf5ce5aa9af55a594c6af27f5a83207d9fa0cc4631ddf570ea94d79b790"
  end

  depends_on "go" => :build

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=homebrew
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/avr"

    generate_completions_from_executable(bin/"avr", shell_parameter_format: :click)
    man1.install Dir["man/man1/*.1"]
    bin.install_symlink bin/"avr" => "avr-cli"
  end

  test do
    assert_match "avr version #{version}", shell_output("#{bin}/avr --version")
    assert_match "avr version #{version}", shell_output("#{bin}/avr-cli --version")
    assert_match "Avrea on the command line.", shell_output("#{bin}/avr --help")
    assert_match "USAGE\n  avr", shell_output("#{bin}/avr --help")
  end
end
