class DockerCredentialHelper < Formula
  desc "Platform keystore credential helper for Docker"
  homepage "https://github.com/docker/docker-credential-helpers"
  url "https://github.com/docker/docker-credential-helpers/archive/refs/tags/v0.9.14.tar.gz"
  sha256 "21c950f59d857354f64b72cd4f33686c9714f1b6a6574e4f65afaec1f8c7210a"
  license "MIT"
  head "https://github.com/docker/docker-credential-helpers.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/amrkmn/tap"
    manifest_sha256 "aefcc128c9419b42fdbc34fbd14febe0f0e5f5ada367903e35c325dbaddfb8c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "3d53ebc81e8d779cd0868d6c1671faec1bcd53eadebaefc158175e4b5252b8cc"
    sha256 cellar: :any,                 arm64_linux:  "e0de46149efb1818bedf8ac2bc1edf43cb4b6c95dce843ae51f27fc491c173a8"
    sha256 cellar: :any,                 x86_64_linux: "5225dc30d71d5bbb52df805053ac6465e9f361a6b5d79fcc0b35aa947947a84d"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "glib"
    depends_on "libsecret"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    if OS.mac?
      system "make", "osxkeychain"
      bin.install "bin/build/docker-credential-osxkeychain"
    else
      system "make", "secretservice"
      bin.install "bin/build/docker-credential-secretservice"
    end
    system "make", "pass"
    bin.install "bin/build/docker-credential-pass"
  end

  test do
    if OS.mac?
      run_output = shell_output("#{bin}/docker-credential-osxkeychain", 1)
      assert_match "Usage: docker-credential-osxkeychain", run_output
    else
      run_output = shell_output("#{bin}/docker-credential-secretservice list", 1)
      assert_match "Cannot autolaunch D-Bus without X11", run_output
    end
    run_output = shell_output("#{bin}/docker-credential-pass list")
    assert_match "{}", run_output
  end
end
