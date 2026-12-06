class Edidsmith < Formula
  desc "Parse monitor EDID, CTA-861 and DisplayID and check HDMI bandwidth"
  homepage "https://github.com/raydeoliveira/edidsmith"
  version "0.2.0"
  license :cannot_represent

  depends_on arch: :arm64
  depends_on macos: :sonoma

  url "https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.0/edidsmith-0.2.0-macos-arm64.tar.gz"
  sha256 "c4198a027ef8e9c46c1c0f778e0dcb6320d81f1d4aedb31dba2fce43ff4f6270"

  def install
    bin.install "edidsmith"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "edidsmith 0.2.0", shell_output("#{bin}/edidsmith --version")
    describe_json = shell_output("#{bin}/edidsmith --describe")
    assert_match "\"schema_version\":1", describe_json
    # The built-in fixture stores 12 name characters, so the 13-character name prints as "XREAL Air/On".
    assert_match "XREAL Air/On (NRL 3a4c:0574)", shell_output("#{bin}/edidsmith edid inspect --fixture xreal-ar-glasses")
  end
end
