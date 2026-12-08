class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.6.tgz"
  sha256 "cdab5de18075b82f76d9c5f41aa9b91e931f6831174807b06f31845f6ebaebba"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "db8c56228da14d53df44caea99a08ac84408db9d65abfc9fe9ff761f6e1f74ce"
    sha256               arm64_tahoe:  "d6bd66038746a3f0963636488e59b066f54e71906e8ec71800eea7b7ad3ce89c"
    sha256 cellar: :any, arm64_linux:  "fe2bbd4d0160ed8d5bfdd04d4552006b492d0123ebbd5d48f299ef1718e1fac9"
    sha256 cellar: :any, x86_64_linux: "1d00fe04e8480add560d0978438c24e799f5574970e3e3fea82a35b61b491583"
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
