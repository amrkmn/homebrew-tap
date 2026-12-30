class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.35.0.tgz"
  sha256 "6fd2b2f285d1b705dd7b258741f7ee3bc629d4d0ff32dcec1cb413859ff268fb"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "b8d906e784f607a3231c7a4db3544b1f8f5087e33cb91d0231e1e106d60a2679"
    sha256               arm64_tahoe:  "a6fd8bafa18f819d6e989ff319ba639ca009d63bba753c85fb0cd4c02662d2bd"
    sha256 cellar: :any, arm64_linux:  "164b0b08eb2c804718fe3a428e74c8b7e728ae2177a120f9e0b87ee64d0294bd"
    sha256 cellar: :any, x86_64_linux: "743080a7384ecac9ebebba9d942214b8d6b41c12e710de504cd2ea634d353b05"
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
