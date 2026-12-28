class SplaudeMacOSRequirement < Requirement
  fatal true
  satisfy(build_env: false) { OS.mac? && MacOS.full_version >= "26.4" }

  def message
    "Splash requires macOS 26.4 or newer."
  end
end

class Splaude < Formula
  desc "Local inference engine for Apple silicon, built around the model"
  homepage "https://github.com/pcvelz/splaude"
  url "https://github.com/pcvelz/splaude/releases/download/1.10.3/splash-1.10.3-arm64-macos26.tar.gz"
  sha256 "121d14ec0d7b4ab5908d2eb1d271cd2593e09de3bc35bcdcf720d6cc3663cf5c"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pcvelz/splaude/releases/download/1.10.3"
    sha256 arm64_golden_gate: "8921fbe7cb0e2d1d730f786c433443932836eb512508cbacea4d4d938147e011"
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on SplaudeMacOSRequirement

  # llguidance's library has no room in its header for a longer name.
  preserve_rpath

  def install
    libexec.install Dir["*"]
    (bin/"splaude").write <<~SH
      #!/bin/sh
      exec "#{opt_libexec}/python/bin/python3" -s -u "#{opt_libexec}/install/launcher.py" "$@"
    SH
    chmod 0755, bin/"splaude"
    # Transition alias: the command was called splash-claude before the rename.
    bin.install_symlink bin/"splaude" => "splash-claude"
    zsh_completion.install_symlink libexec/"install/completions/_splash" => "_splaude"
    bash_completion.install_symlink libexec/"install/completions/splash.bash" => "splaude"
    fish_completion.install_symlink libexec/"install/completions/splash.fish" => "splaude.fish"
  end

  def caveats
    <<~CAVEAT
      Serve a model:
        splaude serve --model unsloth/Qwen3.8-27B-GGUF:UD-Q4_K_M
    CAVEAT
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/splaude --version")
    assert_match "serve", shell_output("#{bin}/splaude --help")
  end
end
