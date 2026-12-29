class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.34.0.tgz"
  sha256 "fc933bb3ccbcdc6fcb1a50fe7ba4eca37d75f2e39a13e0af0f0b6828e39f7d78"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "5741126d810d49af36b4f52bf1f8d8cbab2490f6f2544f3a153cdb76fa4f3b6d"
    sha256               arm64_tahoe:  "4615ec590e8ee89c7c6b23476ef116050b3b3798352b75a453f1c620727d811d"
    sha256 cellar: :any, arm64_linux:  "741dfdc04d7142aa1be30b529af1d5d6db35d8d08c6de326d8e838d619ce33f9"
    sha256 cellar: :any, x86_64_linux: "512ac7e78c0d32bb8fe899975d8fda6181de8dd633301737248e51973ab8b055"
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
