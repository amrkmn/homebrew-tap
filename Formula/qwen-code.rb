class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.10.tgz"
  sha256 "4d8f7905dd92c0de1a87e45302de02422dc2c2f8f511f434718ddee8cd30b890"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "dab841ddb5d17d1f377a0d9baceeecaeaaf75c7933762fdedb61203e745ab28b"
    sha256               arm64_tahoe:  "9b174a8bb2bdd78631e93471d8d18613793227020162a8c8a2d225fd31b07ebb"
    sha256 cellar: :any, arm64_linux:  "2f1d29d5d1f4918ea49a1065ff902014913a02834e968da7022ca77da0971420"
    sha256 cellar: :any, x86_64_linux: "4e7dc6886aef5f79d640a1f1985d7af58225aa8e95d5be0b2aa909686f4209da"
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
