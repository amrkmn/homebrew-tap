class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.35.0.tgz"
  sha256 "6fd2b2f285d1b705dd7b258741f7ee3bc629d4d0ff32dcec1cb413859ff268fb"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "361c6a1f51a92ac3855044f5058f74ffe5a94678848d9b3155572a71fde55eac"
    sha256               arm64_tahoe:  "d7c50a423f0233f7f6d85fd4f2c8b7a50edfe7152e2235a3b88a01d1a75622eb"
    sha256 cellar: :any, arm64_linux:  "5edf0b32c64cd1c517668ff4af739811a1bcb079c37eb54946580ba6ac031708"
    sha256 cellar: :any, x86_64_linux: "564a596651bd178e264484412bc8552694f1a3fb6de8bb3f0127f7abbdf0e5b5"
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
