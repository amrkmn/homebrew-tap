class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.9.tgz"
  sha256 "7c84380a34087096042b0859a472a5c57b889194c0561e552fa6a3f9a20b7afd"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "8ade49aad741eea4ec65af9179f48995f12e7f250a7533d00d4c91c03546fe87"
    sha256               arm64_tahoe:  "ff29aca880743cebdac6f98e16a94809fd11d9b5d78d046704c9c49a6826a6e6"
    sha256 cellar: :any, arm64_linux:  "421ed7341270777e38aca9f3b08fe740671dd267b51dc85275f54062c336a615"
    sha256 cellar: :any, x86_64_linux: "de0531c2f9023b4d31868743a8d336360f732ebd3dd12f2ccec2a82ba92d3253"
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
