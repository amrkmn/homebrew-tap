class Crush < Formula
  desc "Glamourous AI coding agent for your favourite terminal"
  homepage "https://charm.sh/crush"
  url "https://registry.npmjs.org/@charmland/crush/-/crush-1.2.1.tgz"
  sha256 "9d119f15dc528c513d3a70f6fe94d317e9b666715b7fca82295fa4999c8eb840"
  license "FSL-1.1-MIT"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "b9420c40aac3074192e460e8789948784c6fcf824f5be5b24864f20f54a019f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "f57892d98c7ae0c4551f7fb01f6389217d25fbdd2686db58e37890063be0b768"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "33898b3e32d613a225a19bd1e9eccec59a66eb6514682bf550736a585f17fe0c"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "6b60294e338e42f1fbfb0289404a9fa6f801bec500868b1044bbcf40d35f4d5a"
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
