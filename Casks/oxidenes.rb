cask "oxidenes" do
  version "0.3.66"
  sha256 arm:          "be398d02789a89d4800bdcc2ac76b0f40d0ef6859feb5c7a0c77f31b0da8bb89",
         x86_64_linux: "85fa06ef6984356688f7c730f08939dbc3505d941d532966ca44c12c3493b188"

  on_macos do
    url "https://github.com/deaddeadbeef/OxideNES/releases/download/v#{version}/OxideNES-macos-arm64.dmg"

    depends_on arch: :arm64

    app "OxideNES.app"
    binary "#{appdir}/OxideNES.app/Contents/MacOS/oxidenes"

    postflight_steps do
      run "/usr/bin/xattr",
          args:         ["-dr", "com.apple.quarantine", "{{appdir}}/OxideNES.app"],
          must_succeed: false
    end
  end
  on_linux do
    url "https://github.com/deaddeadbeef/OxideNES/releases/download/v#{version}/oxidenes-linux-x64"

    depends_on arch: :x86_64
    container type: :naked

    binary "oxidenes-linux-x64", target: "oxidenes"
  end

  name "OxideNES"
  desc "Cycle-accurate NES emulator with 1990s CRT simulation"
  homepage "https://github.com/deaddeadbeef/OxideNES"

  zap trash: "~/.nes-emulator"
end
