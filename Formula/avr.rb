class Avr < Formula
  desc "Avrea command-line client"
  homepage "https://avrea.com/"
  url "https://github.com/avrea-com/cli/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "d556e941b21a1c06c8c086cd1c7a950e11f3e6699d917c2385819b6255eb39ff"
  license "Apache-2.0"
  head "https://github.com/avrea-com/cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "9b2a121c88e54aaf12155fe499bb6c6425d30fd57b7b6bcd7fdda39adcc263f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "55f4617d24249efbd4f15350d107841598e01cdce337fb4635d7f0b8f9dd8ecb"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "c5d025fbd1c54183ed49aaebc4d0bbccbdc4e23d448891a4faf1de5b6d84a802"
    sha256 cellar: :any,                 x86_64_linux: "d80b9a8fd292002562728e4c539812446d2baba07598d47365934c300c86c3a9"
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
