class Crush < Formula
  desc "Glamourous AI coding agent for your favourite terminal"
  homepage "https://charm.sh/crush"
  url "https://registry.npmjs.org/@charmland/crush/-/crush-1.2.1.tgz"
  sha256 "9d119f15dc528c513d3a70f6fe94d317e9b666715b7fca82295fa4999c8eb840"
  license "FSL-1.1-MIT"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "c295486632e135c787ab687e0b5a6c9efba3f0727806990c46391628fba73625"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "ae27f7b629bdfe780481160e883485670ee07875ad62e3f19e42d68af00ec477"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "2c919eadcd4984b3a7e401142b09679c44b3fb4dc3567bae60f9f41257e411ee"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "699388963e75ad4e3331c00459bd60b2a55d4e7acb6c692acfe389f0b047284f"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]

    generate_completions_from_executable(bin/"crush", "completion")
  end

  test do
    assert_match "crush version v#{version}", shell_output("#{bin}/crush --version")
  end
end
