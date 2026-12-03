class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://github.com/google-gemini/gemini-cli"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.72.0.tgz"
  sha256 "ab9914c5947dd013afa8d8d9177d2950f3149a0ba7a211dcb2ea79ee97f3a236"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "46a1f37c555a3e527431819b454fd068696b0a10f07e1366c3b26d8c7a143eff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "6ea4f2e85050a8b6e826dcd9e16524d6441ced9a943aabe5cdb1b1d984a700c9"
    sha256 cellar: :any,                 arm64_linux:  "09f67a5886cfc99f3f09fd04258dda7fc2953d4a1b1518b4cf96fadb6047c1b9"
    sha256 cellar: :any,                 x86_64_linux: "81ee41d226912155a8b489270df4bf866e12ac535b4b4daf9b66c85a9cd87cc0"
  end

  depends_on "node"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "glib"
    depends_on "libsecret"
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@google/gemini-cli/node_modules"
    node_modules.glob("{bare-fs,bare-os,bare-url,tree-sitter-bash,node-pty}/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    cd node_modules/"@github/keytar" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gemini --version")
    assert_match "Please set an Auth method", shell_output("#{bin}/gemini --prompt Homebrew 2>&1", 41)
  end
end
