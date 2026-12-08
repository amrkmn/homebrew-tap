class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://github.com/google-gemini/gemini-cli"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.73.0.tgz"
  sha256 "e0353318f007d18db3f66033f24d918e0b106ee1b19b904388117cfab06194d0"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "5102d0482045f43c81f68f5e123e78771ea335d743f56cfabceae268488c5aaa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "78a834baccb1b7832b6e87414aae8002f7015542d948d49cf53a68d343b782b4"
    sha256 cellar: :any,                 arm64_linux:  "5cc8a130c128553c793d3827a166a5b315880a64f9696d6c2d216f46b9484481"
    sha256 cellar: :any,                 x86_64_linux: "d66efe3a7d685aa9de51befb6f5e41ff213dfc2b68c0d25c737584ca1bd28c21"
  end

  depends_on "node"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "glib"
    depends_on "libsecret"
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@google/gemini-cli/node_modules"
    node_modules.glob("{bare-fs,bare-os,bare-url,tree-sitter-bash,node-pty}/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    cd node_modules/"@github/keytar" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gemini --version")
    assert_match "Please set an Auth method", shell_output("#{bin}/gemini --prompt Homebrew 2>&1", 41)
  end
end
