class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.6.tgz"
  sha256 "cac81bc88cb8b262ae89eca119a332c28dd4e83870998294c4578dc1061f5a66"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "849f701646b5fd02ce01d11edcdc3a1bbcc7dd3de31c13baa780bb9a3dc078c0"
    sha256               arm64_tahoe:  "0408df24f8abe63171d6c6416602d8ad308df507116313e5246d84707ef7d30f"
    sha256 cellar: :any, arm64_linux:  "f4cbb6d7027ca64f0ff01b70250feec2456bd5a16c7a30961bc6477832580b90"
    sha256 cellar: :any, x86_64_linux: "8c4c18a93dd5d039bbab32449315d223582fdd0ee54d51ef2fcdc1e0eed9bf29"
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
