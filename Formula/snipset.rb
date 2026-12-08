class Snipset < Formula
  desc "Terminal companion for the Snipset snippet manager"
  homepage "https://github.com/belajarcarabelajar/snipset-cli"
  url "https://github.com/belajarcarabelajar/snipset-cli/releases/download/v0.3.6/snipset-cli-v0.3.6-x86_64-unknown-linux-gnu.tar.gz"
  sha256 "f8edf0b0f257033445517aedda76deb7c7b06272c7fe996ea42d9329efe27c87"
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
