class CloudflareSpeedCli < Formula
  desc "CLI for internet speed test via cloudflare"
  homepage "https://github.com/kavehtehrani/cloudflare-speed-cli"
  url "https://github.com/kavehtehrani/cloudflare-speed-cli/archive/refs/tags/v1.0.13.tar.gz"
  sha256 "87048e0dc00d4067c680fb6309f59fa524dc23bcfc4801177ce783f4b79e99c9"
  license "GPL-3.0-only"
  head "https://github.com/kavehtehrani/cloudflare-speed-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "8bcf93a46ae5356a927e928abc4ebf029e315cb29e99dafa6db50af184cde2c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "417b14b51f446d09adadb6d504a2e95137fa5f8a715c9ba7114143f1ecff09bf"
    sha256 cellar: :any,                 arm64_linux:  "0814311cffb17c4550c7aa74d29aff97932aa83aaf89d85f5447adb588571080"
    sha256 cellar: :any,                 x86_64_linux: "f0c57eb5bcf3c34bf603dfea05d387f18845073ab6c998829b68bc998d8dd14e"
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
