class Age < Formula
  desc "Simple, modern, secure file encryption"
  homepage "https://age-encryption.org"
  url "https://github.com/FiloSottile/age/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "9f0d15f26b5cc6c8f5770ba7442c3d42196eb8a10f9ac136c8dae06408a74a72"
  license "BSD-3-Clause"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "ef26cf9d4a41733b8655c58c845f4bda5bce7efe2aecfa1d6d2f7fa21939fbae"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "2fca570784c42f5a73a1a0aec0b2f83c2afbd7321efaf72dcd8b7bb33c8502f6"
    sha256 cellar: :any,                 x86_64_linux: "4c2e6f924679f0e13402c2e6254d402893e39daef9bb6ba9095e1f4d54493b9f"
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
