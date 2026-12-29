class LibrespeedCli < Formula
  desc "Command-line client for LibreSpeed"
  homepage "https://github.com/librespeed/speedtest-cli"
  url "https://github.com/librespeed/speedtest-cli/archive/refs/tags/v1.0.16.tar.gz"
  sha256 "005fa1adaaf5046dc010491823131fdf81d8d140dfce2a6ad5103d2302fb04f1"
  license "LGPL-3.0-only"
  head "https://github.com/librespeed/speedtest-cli.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "b45cbf4a5e411ce7f8ab058d03d89bb554742863c8390de686cd7ec8617d28e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "7a692cd4a6a75b9437c81bb10747b371ef5abcd918c73a5e054e3b13181010eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "9ffddb151b23bec1ffd670d82eb878910fa2093baf13aefaefa1f3e467c729d4"
    sha256 cellar: :any,                 x86_64_linux: "44bc09a8717ae93926f7e871940672ccd0abf4c799f416140b307d6ffff52a43"
  end

  depends_on "go" => :build

  def install
    defs_path = "github.com/librespeed/speedtest-cli"
    build_date = Time.now.utc.strftime("%Y-%m-%d %H:%M:%S UTC")

    ldflags = %W[
      -s -w
      -X "#{defs_path}/defs.ProgName=#{name}"
      -X "#{defs_path}/defs.ProgVersion=#{version}"
      -X "#{defs_path}/defs.BuildDate=#{build_date}"
    ]

    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/librespeed-cli --version")
  end
end
