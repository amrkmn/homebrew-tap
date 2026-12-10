class Crush < Formula
  desc "Glamourous AI coding agent for your favourite terminal"
  homepage "https://charm.sh/crush"
  url "https://registry.npmjs.org/@charmland/crush/-/crush-1.0.0.tgz"
  sha256 "f685ebb82dc50bc4100aa2d68bdfe0937f46364f10b58247400c8faf25055476"
  license "FSL-1.1-MIT"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "e0f22555b076c13d8d092b98e44411e0a4387a2973775bc8088b471628fbd13f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "624a620eed75bb665c7d7f9bebb673e4e6100bcea80721f1a4a01f457c7e599a"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "b20e026905659f371582f8baa2bba6ef7869629d8f7c62bf39b964a19ec3b701"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "38ee19d5de6d9b971b90006453e7fec728fe4339926c90b51fbf4cffbeb2669a"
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
