class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.5.tgz"
  sha256 "b100b316e275eed77312f1ca841311944d32007566d46784858fd69b7287b752"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "c11b705ae77fb6b950424d5dfdf35516cf5cb0812ddcbd62190024d59cb79978"
    sha256               arm64_tahoe:  "795175651eb71165ec4743cb5dc934daf63187189e6c06b72abf0cb6cb004380"
    sha256 cellar: :any, arm64_linux:  "3900de40f457c21ae2bc99f2ff3fec3f9b72a6e0127d20847e432338f9c41285"
    sha256 cellar: :any, x86_64_linux: "5036459aee74fcb34334b4111d8f61346f4ae3941f8616d107f3771e17a76635"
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
