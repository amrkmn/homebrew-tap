class CloudflareSpeedCli < Formula
  desc "CLI for internet speed test via cloudflare"
  homepage "https://github.com/kavehtehrani/cloudflare-speed-cli"
  url "https://github.com/kavehtehrani/cloudflare-speed-cli/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "35955e9952e0b25f9333653e1e761b3a48f5f7d3a59a1c2c0c172da662346420"
  license "GPL-3.0-only"
  head "https://github.com/kavehtehrani/cloudflare-speed-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "520409c51887e9b3b8347903eadaa6d298739dfc08ac1ce1016e53bbc43d62d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "2ed5957af5da409cc1d9d66e544bc95ad108142e515cb24f3ca24182380b2158"
    sha256 cellar: :any,                 arm64_linux:  "67468ea6e235cf876949a690356070a9b362d8a7aa1eb9082d697537d123645f"
    sha256 cellar: :any,                 x86_64_linux: "d1b2ee09d9f507583940bc0414a2a2bcb710dc5a5f11f8d32eef1b780b68a8db"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cloudflare-speed-cli --version")

    output = shell_output("#{bin}/cloudflare-speed-cli --json --skip-diagnostics " \
                          "--auto-save false --download-duration 1s --upload-duration 1s")
    assert_equal "https://speed.cloudflare.com", JSON.parse(output)["base_url"]
  end
end
