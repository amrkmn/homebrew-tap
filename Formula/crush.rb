class Crush < Formula
  desc "Glamourous AI coding agent for your favourite terminal"
  homepage "https://charm.sh/crush"
  url "https://registry.npmjs.org/@charmland/crush/-/crush-1.1.0.tgz"
  sha256 "d0a4cae49397a6b069a384d8404f501b665ce8537a6972f98d76da3fe90888ed"
  license "FSL-1.1-MIT"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "530d397775f86fcb549b846d7182b29ba24b16cd3963e6636067d1ab72a95dd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "56df6f58d68969675f3a75f4abbba5785778dd78fd3c130ed8a8609bd8519417"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "bcaf20d8305b40d1dc7e62b80a2fdeb98ca294c7eeb67cdd5609b5ff5f8daa1d"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0defadbde20c029068cfd7fd45f8fbd6318b751ae7c463eff1a068a3dcaa9e89"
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
