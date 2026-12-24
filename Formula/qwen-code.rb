class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.31.1.tgz"
  sha256 "4f87e295c47d63850b1701df295c63acfef92e892d777821415c6813a6a4d2ed"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "c11f5fb92cf8657eb23d94f6f7bcddd6c9435cddab7ae57ca7e32de9dd70df2f"
    sha256               arm64_tahoe:  "66ff41a9e3c2275babbab633161cc1ea3db74bad1b37138bf8ad0598659dacfa"
    sha256 cellar: :any, arm64_linux:  "668456ed133891d0a0db94b44d30f2cdcbc760fe65e88c61c8baf7778b49172c"
    sha256 cellar: :any, x86_64_linux: "3e3bcfa8f82688563af8c24906f0c7432b484a653ce349a0e5963e9e78053b5d"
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
