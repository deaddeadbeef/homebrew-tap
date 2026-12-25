cask "oxidenes" do
  version "0.3.78"
  sha256 arm:          "fdc20ad972fd7acc919d5356e53a0db71504dd80cdeb685c657ea0625876270c",
         x86_64_linux: "6a5140487fd1cd54fedadbd2ee7e61130e98710483ab6107ce7e69e515aa7775"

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
