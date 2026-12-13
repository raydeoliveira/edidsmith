class Edidsmith < Formula
  desc "Parse monitor EDID, CTA-861 and DisplayID and check HDMI bandwidth"
  homepage "https://github.com/raydeoliveira/edidsmith"
  version "0.2.2"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.2/edidsmith-0.2.2-macos-arm64.tar.gz"
    sha256 "0723bea599833b6ced3d48262f3c065963cd571b4e76c839fa4aee8855a5df7a"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.2/edidsmith-0.2.2-linux-x86_64.tar.gz"
    sha256 "484f054a162c8ef9ef36e485fea3f7e7c5d84002ed9657ed2470c633c602f1e1"
  end

  def install
    bin.install "edidsmith"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "edidsmith 0.2.2", shell_output("#{bin}/edidsmith --version")
    describe_json = shell_output("#{bin}/edidsmith --describe")
    assert_match "\"schema_version\":1", describe_json
    # The built-in fixture stores 12 name characters, so the 13-character name prints as "XREAL Air/On".
    assert_match "XREAL Air/On (NRL 3a4c:0574)", shell_output("#{bin}/edidsmith edid inspect --fixture xreal-ar-glasses")
  end
end
