cask "oxidenes" do
  version "0.3.58"
  sha256 arm:          "a3307960d0cd023ff50bf294ff49a7e7e7cfa27385ef6246205a4953beb47dc3",
         x86_64_linux: "7e2b5a0299bf1dd31b3b91ed130293fac3f27378669b7596e2f4101b3c870983"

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
