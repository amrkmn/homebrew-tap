class Regclient < Formula
  desc "Docker and OCI Registry Client in Go and tooling using those libraries"
  homepage "https://regclient.org/"
  url "https://github.com/regclient/regclient/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "5c3e02387dd6131d4a75d76dd2d8d363cf94f5672cbfc9af68f4d7f572599b4b"
  license "Apache-2.0"
  head "https://github.com/regclient/regclient.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "dbd4f09f88b5530aae78cbcf1a1c5b82079ced79e5319900daaaaab73083f1b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "77ef19b8a7f8bf9536c904420a87f458f31c62ab7497368ce2c28372d72c6ea6"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "9a309a0721e3ed35d0f7eab468053a53e518ce3c0ac48625409e9384887861c6"
    sha256 cellar: :any,                 x86_64_linux: "3cab8f91122756defa13b49ba98c93cf994600dbd73454ccb0c3ae5a2ca676b3"
  end

  depends_on "go" => :build

  def install
    ldflags = "-s -w -X github.com/regclient/regclient/internal/version.vcsTag=#{version}"
    ["regbot", "regctl", "regsync"].each do |f|
      system "go", "build", *std_go_args(ldflags:, output: bin/f), "./cmd/#{f}"

      generate_completions_from_executable(bin/f, shell_parameter_format: :cobra)
    end
  end

  test do
    output = shell_output("#{bin}/regctl image manifest docker.io/library/alpine:latest")
    assert_match "docker.io/library/alpine:latest", output

    assert_match version.to_s, shell_output("#{bin}/regbot version")
    assert_match version.to_s, shell_output("#{bin}/regctl version")
    assert_match version.to_s, shell_output("#{bin}/regsync version")
  end
end
