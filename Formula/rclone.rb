class Rclone < Formula
  desc "Rsync for cloud storage"
  homepage "https://rclone.org/"
  url "https://github.com/rclone/rclone/archive/refs/tags/v1.76.1.tar.gz"
  sha256 "5fc4291ed3323bf39ea073b030b02afecf0b016d9e465b66d59f03781877cdaf"
  license "MIT"
  head "https://github.com/rclone/rclone.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "9e6f7aa989b236e4aa2f5bb7254ea547354e3960ca90000e769b32adc8a13dcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "55a276d2b19c7c1aaa72a6a99baf38a6842123bd73e70570c87a31a905afa334"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "8926ea2b25942f1d8e76c13ee43c71667ab39b4a8ce9af480cf3718ac9556c5f"
    sha256 cellar: :any,                 x86_64_linux: "44a1b41d667b1cf88765996bba625102b94c77b9f0acb58c353cefe3cf17e46c"
  end

  depends_on "go" => :build

  def install
    ldflags = %W[
      -s -w
      -X github.com/rclone/rclone/fs.Version=v#{version}
    ]
    tags = "brew" if OS.mac?
    system "go", "build", *std_go_args(ldflags:, tags:)
    man1.install "rclone.1"
    system bin/"rclone", "genautocomplete", "bash", "rclone.bash"
    system bin/"rclone", "genautocomplete", "zsh", "_rclone"
    system bin/"rclone", "genautocomplete", "fish", "rclone.fish"
    bash_completion.install "rclone.bash" => "rclone"
    zsh_completion.install "_rclone"
    fish_completion.install "rclone.fish"
  end

  def caveats
    <<~EOS
      Homebrew's installation does not include the `mount` subcommand on macOS which depends on FUSE, use `nfsmount` instead.
    EOS
  end

  test do
    (testpath/"file1.txt").write "Test!"
    system bin/"rclone", "copy", testpath/"file1.txt", testpath/"dist"
    assert_match File.read(testpath/"file1.txt"), File.read(testpath/"dist/file1.txt")
  end
end
