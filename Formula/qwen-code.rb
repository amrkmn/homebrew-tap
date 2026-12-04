class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.4.tgz"
  sha256 "bfbfa54afc497804da8934760125f54d36d07b9cd815cdcce53ed256089dc874"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "18bba7bdbdb219ea9a0bab682f1a4a8b9064cd2a9cf3d42ddfbf33f4be6b2f17"
    sha256               arm64_tahoe:  "ac2ea5d11c3adcb390576f01bc3f45dc2e1df703cb471706ac0ece78f40aa6c3"
    sha256 cellar: :any, arm64_linux:  "9fa916752810e554710941ea994f80fe6a15098a07c0a8384d7cc5caa17119ba"
    sha256 cellar: :any, x86_64_linux: "a39a4811e429150766ac08a0f135dec7065dc160aaba6c14ee7ea8e2b473892b"
  end

  depends_on "node"
  depends_on "ripgrep"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    qwen_code = libexec/"lib/node_modules/@qwen-code/qwen-code"

    # Remove incompatible pre-built binaries
    rm_r(qwen_code/"vendor/ripgrep")
    rm_r(qwen_code/"opentui-assets") if (qwen_code/"opentui-assets").exist?

    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.intel? ? "x64" : "arm64"
    (qwen_code/"node_modules/node-pty/prebuilds").glob("*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    qwen_code.glob("node_modules/@qwen-code/audio-capture/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    %w[landlock-run session-scan].each do |vendor_dir|
      (qwen_code/"vendor"/vendor_dir).glob("*").each do |dir|
        rm_r(dir) if dir.basename.to_s != "#{arch}-#{os}"
      end
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qwen --version")
    assert_match "No MCP servers configured.", shell_output("#{bin}/qwen mcp list")
  end
end
