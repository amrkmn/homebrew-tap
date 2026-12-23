class Avr < Formula
  desc "Avrea command-line client"
  homepage "https://avrea.com/"
  url "https://github.com/avrea-com/cli/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "192070bb6416a9d00f3bc01c44c683f07c1937c6b663821d9493eb1f3cfe6da2"
  license "Apache-2.0"
  head "https://github.com/avrea-com/cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "547001c4d1d8678689d9b78ab8a49f28981ed994beb66d37439bbdbdaa8b1476"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "71da090b15c1f83e2c46c5b047e75e20f3acacea227fd142383ab765df1910d6"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "0e27bfbc46ad35637a6fd98d1429de6ec9221246d0af3029e46a3bc88930af61"
    sha256 cellar: :any,                 x86_64_linux: "a4ac0c0443c08690c9c30f2be77c2d7d806e0871d125644d970804c1e2b1e148"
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
