class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.35.1.tgz"
  sha256 "350f7b52e188bcb17ff9a3aed8324a91cd815a6e0ac68b87afec9a2266cd5c2d"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "40bdf6dd5e0da0fbe0e6db7a635050b52e2c47ee58e467eb3aaafbfa29006251"
    sha256               arm64_tahoe:  "b40a3f0cb17df6b1b0f62f8ecf6bfa4c8f984329e056ce77d80fff479b2184d3"
    sha256 cellar: :any, arm64_linux:  "175cd004f1eada7cf4a88bcdd9fae285a34a0fb81bd20533c17c2b2a3d7053d3"
    sha256 cellar: :any, x86_64_linux: "f5e2198f7ae07c4454d211079b34462b1b278ea193be76a6590604614c290299"
  end

  depends_on "node"
  depends_on "ripgrep"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    qwen_code = libexec/"lib/node_modules/@qwen-code/qwen-code"

    # Remove incompatible pre-built binaries
    rm_r(qwen_code.glob("node_modules/@qwen-code/native-*/vendor/ripgrep"))
    rm_r(qwen_code/"opentui-assets") if (qwen_code/"opentui-assets").exist?

    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.intel? ? "x64" : "arm64"
    (qwen_code/"node_modules/node-pty/prebuilds").glob("*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    qwen_code.glob("node_modules/@qwen-code/audio-capture/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qwen --version")
    assert_match "No MCP servers configured.", shell_output("#{bin}/qwen mcp list")
  end
end
