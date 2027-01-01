class Snipset < Formula
  desc "Terminal companion for the Snipset snippet manager"
  homepage "https://github.com/belajarcarabelajar/snipset-cli"
  url "https://github.com/belajarcarabelajar/snipset-cli/releases/download/v0.3.8/snipset-cli-v0.3.8-x86_64-unknown-linux-gnu.tar.gz"
  sha256 "084f5c57e3b1226d3c66368073aee5c0726093f2e699d38df53d7260837c206c"
  license :cannot_represent

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on :linux

  def install
    odie "Snipset CLI has no ARM build yet" if Hardware::CPU.arm?

    bin.install "snipset"
    bin.install "shell/snipset-shims.sh" => "snipset-shims"
    bash_completion.install "shell/completion.bash" => "snipset"
    pkgshare.install "shell/snipset.sh", "shell/tab.sh"
    prefix.install "LICENSE", "THIRD-PARTY-NOTICES.txt"
  end

  test do
    assert_match "snipset #{version}", shell_output("#{bin}/snipset --version")
  end
end
