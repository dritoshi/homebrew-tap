class Gputally < Formula
  desc "Menu bar app that shows your GPU usage on Slurm supercomputers"
  homepage "https://github.com/dritoshi/GPUTally"
  url "https://github.com/dritoshi/GPUTally/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "845e34058d37a45eebe2572d3b0cb5448ea2cca189f4879ff09970b6a52363ee"
  license "MIT"
  head "https://github.com/dritoshi/GPUTally.git", branch: "main"

  depends_on macos: :sonoma
  uses_from_macos "swift" => :build

  def install
    # Homebrew already builds in a sandbox, and SwiftPM can't start its own inside it.
    system "scripts/build-app.sh", "--disable-sandbox"
    prefix.install "dist/GPUTally.app"
    (bin/"gputally").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/GPUTally.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start GPUTally (it appears in the menu bar):
        gputally

      To open it from the Applications folder as well:
        ln -s "#{opt_prefix}/GPUTally.app" /Applications/

      After an upgrade, run gputally again. The old version quits by itself.
    EOS
  end

  test do
    app = prefix/"GPUTally.app"
    plist = app/"Contents/Info.plist"
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract CFBundleShortVersionString raw #{plist}").strip
    system "/usr/bin/codesign", "--verify", "--strict", app
  end
end
