class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://github.com/google-gemini/gemini-cli"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.1.tgz"
  sha256 "12d15ca4ec5e94022ef7a82ea18328beb3c785d3cdb5fc1c42504f84bf2ae412"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "726ebbd3dd39c37a4f39120fd353127c40acb2d21825a4cdd787515ca03c0b30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "0c76bf1bbd5c968e97761fbda083ea59f3fda7ccc8a1124a73e21807dc1549a7"
    sha256 cellar: :any,                 arm64_linux:  "643a6f9b27bdabd1167f170f4010a06a70e0cef0046bd7ace8f04a4f37808579"
    sha256 cellar: :any,                 x86_64_linux: "739ad14fda9ef9a9d01467bb444e392d93bf7a3c22641eabe18694a42cdb4e80"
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
