class Age < Formula
  desc "Simple, modern, secure file encryption"
  homepage "https://age-encryption.org"
  url "https://github.com/FiloSottile/age/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "9f0d15f26b5cc6c8f5770ba7442c3d42196eb8a10f9ac136c8dae06408a74a72"
  license "BSD-3-Clause"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "6b269c92c8137fdc02f0daf6c474a559b232299e1289beece88f987c28fd1c1c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "47c30c38203a74f7d95796c8e937928a69a12ce7737afffcb5627740620314ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "212878879bd90bb13406047c4ba3bf765a0142025b14b4ab16241a5c29b8f7b5"
    sha256 cellar: :any,                 x86_64_linux: "f4df7d81c66483fa4c7df990f2595012bc440fec5cd0cbb6cc5a3145bacccc07"
  end

  depends_on "go" => :build

  def install
    ldflags = "-s -w -X main.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/age"
    system "go", "build", *std_go_args(ldflags:, output: bin/"age-keygen"), "./cmd/age-keygen"

    man1.install "doc/age.1"
    man1.install "doc/age-keygen.1"
  end

  test do
    system bin/"age-keygen", "-o", "key.txt"
    pipe_output("#{bin}/age -e -i key.txt -o test.age", "test", 0)
    assert_equal "test", shell_output("#{bin}/age -d -i key.txt test.age")
  end
end
