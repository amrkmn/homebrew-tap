class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.31.1.tgz"
  sha256 "4f87e295c47d63850b1701df295c63acfef92e892d777821415c6813a6a4d2ed"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "137e1960cf157a6e36410feca3d3d71392b7e9b4eaed26d9e12dcda94d9fde68"
    sha256               arm64_tahoe:  "f37f95b822d24362b65dcccd0827dd68a98d8a9c7897a26be0c4ef99e45fd5db"
    sha256 cellar: :any, arm64_linux:  "f7fd6e222d7b0047742b88cede84a6b6a08ded524f5c6f3c5d0408f48ac14ca8"
    sha256 cellar: :any, x86_64_linux: "2e251bee31938cb0a508e683025ffe73cb5505d77549296b8bf94299a5eca095"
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
