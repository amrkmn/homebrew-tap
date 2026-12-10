class Crush < Formula
  desc "Glamourous AI coding agent for your favourite terminal"
  homepage "https://charm.sh/crush"
  url "https://registry.npmjs.org/@charmland/crush/-/crush-1.0.0.tgz"
  sha256 "f685ebb82dc50bc4100aa2d68bdfe0937f46364f10b58247400c8faf25055476"
  license "FSL-1.1-MIT"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "4de25a92f356a970252d6e7bdf45c6219e59958973ec7da37c8c50fd2ec96236"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "0c8ddaef1709fd36ed9cab79f4d6f3d591c4c43d715a988f6913a246d3204135"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "a7fd16093616952d3da559e47c985fd20826eb2e19714b5bdaa9b3c3cda6663f"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "23dab46fa26feee4b65499918621b7a434e1923ca268fd7e4f1570975cd1bf00"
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
