class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.10.tgz"
  sha256 "4d8f7905dd92c0de1a87e45302de02422dc2c2f8f511f434718ddee8cd30b890"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "9414d197cabcf4ae4878ea4dfd60e39540a843601150d29f3f858e43f052676f"
    sha256               arm64_tahoe:  "9839e9f64c6369612806b57afc1c56789a1cce032fc5a3ff3cd13dba26478322"
    sha256 cellar: :any, arm64_linux:  "48fff463212c2c864844d2dd6582bf58fa4a4281bdb9533f0250cfe416fcaf14"
    sha256 cellar: :any, x86_64_linux: "388bf6c90c2392219f42f45fc358217913e00b6d449de3e48972c7ace1353298"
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
