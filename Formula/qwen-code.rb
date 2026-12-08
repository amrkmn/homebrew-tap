class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.7.tgz"
  sha256 "b88af82c858d6adc0f60da7e57a621e30f18a32fb59185812e77498e6dba2af1"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "83a946d5e9b9ee411ce8db58c49ac1438c79c2744549d9ef9a9028aea5fa12d8"
    sha256               arm64_tahoe:  "cc3c712807090b270ef77750d5fb9b2ea0be510bbdbbb01b05377e02dfbeea26"
    sha256 cellar: :any, arm64_linux:  "adaf18d1ff90c58466018b1bab365705343ec8171f9a84e74ce5abc61fd5fefc"
    sha256 cellar: :any, x86_64_linux: "d75414af7cdc62d2dd96d8a5a16e8dc9278c65340e024459edef0c0148dc2dc1"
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
