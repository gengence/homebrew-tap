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

  bottle do
    root_url "https://github.com/gengence/homebrew-tap/releases/download/pdce-0.1.0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b572941dcc8df14533f8817eb33e98e81e2ba0c2e3ebd700ee98bf246141aeca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "692282da5b2b4300f24d0f6c9b54ff1957a1d3afd24cd67fe68ff34320f3cc1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2019aeac21c33a85a7cc9c6f2fcefcef16349cfc85cc82fe4bbf900c6aacb78f"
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
