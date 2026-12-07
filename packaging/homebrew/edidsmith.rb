class Edidsmith < Formula
  desc "Parse monitor EDID, CTA-861 and DisplayID and check HDMI bandwidth"
  homepage "https://github.com/raydeoliveira/edidsmith"
  version "0.2.1"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.1/edidsmith-0.2.1-macos-arm64.tar.gz"
    sha256 "2f887a398cf4d60778b516d1137ef4c1f9cf27db049e6ec2addd4f18ed8c968b"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.1/edidsmith-0.2.1-linux-x86_64.tar.gz"
    sha256 "a1319156ac18b65faaa5c62569ae7eb11e0ca4b2e7dc8e60e53d8c02eff8d874"
  end

  def install
    bin.install "edidsmith"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "edidsmith 0.2.1", shell_output("#{bin}/edidsmith --version")
    describe_json = shell_output("#{bin}/edidsmith --describe")
    assert_match "\"schema_version\":1", describe_json
    # The built-in fixture stores 12 name characters, so the 13-character name prints as "XREAL Air/On".
    assert_match "XREAL Air/On (NRL 3a4c:0574)", shell_output("#{bin}/edidsmith edid inspect --fixture xreal-ar-glasses")
  end
end
