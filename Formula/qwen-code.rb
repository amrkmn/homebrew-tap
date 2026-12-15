class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.3.tgz"
  sha256 "14cdea2ea143dcc7d2057f190e167aeb1a6cbc132796d76195f0234f0679d821"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "bfb5c2a321ff593aec3aad0561dfce1121c20c417b3c1c641e70c1e5d0ca8b1e"
    sha256               arm64_tahoe:  "dcbbae0b709c9f327babfa47a921f059fdd3c99f6bd4000c65be3c796149bdb6"
    sha256 cellar: :any, arm64_linux:  "7da0e227031115247f14b1ac1db65c523e6337fe6238db17f84fa0de785beacd"
    sha256 cellar: :any, x86_64_linux: "ad2d1c58d241f56a1709bce306121c839601074e9a8a9f866d119b7d8b8b188a"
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
