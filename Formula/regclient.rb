class Regclient < Formula
  desc "Docker and OCI Registry Client in Go and tooling using those libraries"
  homepage "https://regclient.org/"
  url "https://github.com/regclient/regclient/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "5da3b423ad9f0d2389a6f59ac3c000907317bdc019b7e61fc1e1bacc3b3b25b1"
  license "Apache-2.0"
  head "https://github.com/regclient/regclient.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "97879846af8a4ce5224e5a290136f385b6a97146fb47982b49930784c2a4a16a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "4ddd52d77b883e84869b9c15addf1b45d8cd4f3fd818e0a5983978900ae0e5d6"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "4ffde7026ce036b5d5b0988703cae357c4da0a0eb1e137eef40a0cc3a988be27"
    sha256 cellar: :any,                 x86_64_linux: "b9a951044b4b4b6536bbd576f3c6da05279eb00f40a293d861c5f8500bf78c4d"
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
