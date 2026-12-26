class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.32.0.tgz"
  sha256 "107a4948cccc40fc54d8ff3b1033cafe7e30e14aaf329cf460c87548d858f70f"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "f23ec797a796961fd68605649ca50e1733b94837a06bc321d149366ddaa12156"
    sha256               arm64_tahoe:  "50f66eb804961195a223c297e00f76b8e7c12cd2c4b44f100fe25425f540793a"
    sha256 cellar: :any, arm64_linux:  "d167f17dd215b2163ceb4e049d3f50cfc666948032b29e411bfed548b5e5355b"
    sha256 cellar: :any, x86_64_linux: "db59e1111083f8a2c58afce9cc4a88d9b0b8f207723da55498d90970450fa5a1"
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
