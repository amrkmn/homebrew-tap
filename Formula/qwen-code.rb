class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.8.tgz"
  sha256 "54afad31d02cb94ee2772c3413d1e6772d88d72b2dc21ba831300b8a376ca591"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "23d29e3fb1ba3e45ba21a47507a0bfbc2c62cf9805266ce4ae1ef043fecccb45"
    sha256               arm64_tahoe:  "7d870bdd3230039e54c563a9f10ad3406f721353b229dfd6703d3580938eee17"
    sha256 cellar: :any, arm64_linux:  "e673f9dff4cea1e40c67d9e2641c38f931cd228f5b77ea2cf5ab59d322e48b4c"
    sha256 cellar: :any, x86_64_linux: "26c6c68e72f463b89781e7f63747ac77e26ef6762c087f807de01081772c7d93"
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
