cask "oxidenes" do
  version "0.3.77"
  sha256 arm:          "5027cbda52d9f193f15030d7e0cb56830a2fcfc7b1feafb57a14564aae3dd37d",
         x86_64_linux: "3b15c4b5d76027174d54eadb730aabcd5cb8d5790e21dca1d939fb51146ae75d"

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
