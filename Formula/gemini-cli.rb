class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://github.com/google-gemini/gemini-cli"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.72.1.tgz"
  sha256 "105333b8ec5342d6d626d189bb6360c946d6b231f6cd69126aa52aeba6c565c1"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "92b009ffedf3eb41722227e4de96a2f037bb7f1a1c5bc602bedcf7ab276a1548"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "691d9b15ecea6d5b4443600f85531a1c95243c244c883007ba732e67e88573a8"
    sha256 cellar: :any,                 arm64_linux:  "0abd8062135d562f64190d632ca08d3f2de9c8cf75497e646c96ffd498605d48"
    sha256 cellar: :any,                 x86_64_linux: "29f1a20878025fad8b7ace8364c1fdbd865782b75a204275213300ab36301652"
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
