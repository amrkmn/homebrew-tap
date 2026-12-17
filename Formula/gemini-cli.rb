class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://github.com/google-gemini/gemini-cli"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.1.tgz"
  sha256 "12d15ca4ec5e94022ef7a82ea18328beb3c785d3cdb5fc1c42504f84bf2ae412"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "250bc286d1a59fe76a6473fd0a855a620cd8c5fe1d3023c78a710b2bd1f3c1b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "095d62b6b8b89e6d10cafcd4a83da1d7a0a50f0ec81d60f08126e5e0822ac243"
    sha256 cellar: :any,                 arm64_linux:  "7ef9a787d85c688b4c0efdaa2574fe3c49987b79d121ffdcf16fec3379ea6e37"
    sha256 cellar: :any,                 x86_64_linux: "88c56b0488d8880786b580698c4eaf752801bc0f747e9ccd9bc5f8b65dfe9338"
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
