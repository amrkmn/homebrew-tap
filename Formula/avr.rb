class Avr < Formula
  desc "Avrea command-line client"
  homepage "https://avrea.com/"
  url "https://github.com/avrea-com/cli/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "d556e941b21a1c06c8c086cd1c7a950e11f3e6699d917c2385819b6255eb39ff"
  license "Apache-2.0"
  head "https://github.com/avrea-com/cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "b9a25c976cef318eb05a40ecce34ee360d13985213cafc52a4770122d73a2b84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "7425d5427f374dad06bb2be6f4d1dc5eee23f58390ae9c03f085c728c43a5e67"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "5acccd262c0c9da1a0633ab7f95aa0d3593fdf90923a17acf18ae249765326c5"
    sha256 cellar: :any,                 x86_64_linux: "edb1bb28fe1b9212f593510a55aeec3dd3605de64d03d877a6c88c8982fce76f"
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
