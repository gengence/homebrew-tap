class Pdce < Formula
  desc "Archive, export, and delete Discord messages"
  homepage "https://github.com/gengence/pdce"
  url "https://github.com/gengence/pdce/releases/download/cli-v0.1.0/pdce-0.1.0-source.tar.gz"
  sha256 "9a440b91a1d7cea1aa968de4acee5c07969980bc0d9b6830839b09cec07d7c28"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^(?:cli-)?v(\d+\.\d+\.\d+)$/i)
    strategy :github_releases
  end

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  test do
    channel = testpath/"Messages/c123"
    channel.mkpath
    (channel/"channel.json").write '{"id":"123","name":"Test","type":"DM"}'
    (channel/"messages.csv").write <<~CSV
      ID,Timestamp,Contents,Attachments
      456,2023-09-09 00:00:00,Homebrew,
    CSV
    ENV["PDCE_DB"] = (testpath/"archive.db").to_s
    system bin/"pdce", "import", ".", "--account", "789"
    system bin/"pdce", "export", "123", "--offline", "-o", "out.json"
    assert_equal "Homebrew", JSON.parse((testpath/"out.json").read).dig("messages", 0, "content")
  end
end
