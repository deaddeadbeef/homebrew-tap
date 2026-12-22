cask "oxidenes" do
  version "0.3.68"
  sha256 arm:          "7fee82b0ceb9150cd3f4f5a625bfe261e51c4ebd26e7b77c8991e44c664799c5",
         x86_64_linux: "3e0cd0dd58b59de0a8a527d7af86fd2d8cd29233203c987fe4c2b0c87ffca653"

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
