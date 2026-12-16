class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.3.tgz"
  sha256 "14cdea2ea143dcc7d2057f190e167aeb1a6cbc132796d76195f0234f0679d821"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "f125d5a61a663483a66eb1db49456b7455dbe9f7f1aa51fbd152b46403ca9bae"
    sha256               arm64_tahoe:  "67f31bd17bdad6564312e8fe478fe0420552f0007b860879488fcd5ef53e847b"
    sha256 cellar: :any, arm64_linux:  "a49581e6208d5afbfecf9b9d86ebf833b44c5a6164f47bc6abfefde200085758"
    sha256 cellar: :any, x86_64_linux: "078e2b3c772e9efb04641d4e913874402d4ecde1fbb5193416b74936547ff208"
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
