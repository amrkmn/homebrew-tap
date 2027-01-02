class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.36.1.tgz"
  sha256 "82a7b02a5fadf6342604975266bec5163f8b80d6c950d286906bea32d741da3f"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "e5b7f6acc51955b196a33b149e0d733ee2464a151c6306f0a4e72f1a03388cea"
    sha256               arm64_tahoe:  "02bffcdfcb75e7f854f7bea539ba93a8b10d297214a5458871e787603c431c84"
    sha256 cellar: :any, arm64_linux:  "cc6259cd8f8593ef23aba52f1e88d6eba09d3b4cd4bcdb644d07b320887215f5"
    sha256 cellar: :any, x86_64_linux: "c0195cc19fe8b877a92c0ec2a459016359cf3c9bd069c5de6e57125375530c40"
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
