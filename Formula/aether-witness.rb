class AetherWitness < Formula
  desc "High-speed macOS accessibility tree daemon for AI agents"
  homepage "https://github.com/aetherontap/Aether"
  version "0.4.0"

  url "https://github.com/aetherontap/Aether/releases/download/v0.4.0/aether-witness-v0.4.0-macos-universal.tar.gz"
  sha256 "d3ce13b2fa70a956c311b2b900b2bd23d5bc42a55230b719a9ad0ae10ff148e0"

  depends_on :macos

  def install
    bin.install "witness"
  end

  def post_install
    # Generate auth token if not present
    token_dir = Pathname.new("#{Dir.home}/.config/aether")
    token_file = token_dir / "token"
    unless token_file.exist?
      token_dir.mkpath
      token = `openssl rand -hex 32`.strip
      token_file.write(token)
      token_file.chmod(0600)
      ohai "Generated auth token in #{token_file}"
    end
  end

  def caveats
    <<~EOS
      Aether Witness requires macOS Accessibility permission:
        System Settings > Privacy & Security > Accessibility

      Start the daemon:
        AETHER_TOKEN=$(cat ~/.config/aether/token) witness

      Run diagnostics:
        witness --doctor

      Connect a WebSocket client:
        websocat -H "Authorization: Bearer $(cat ~/.config/aether/token)" ws://127.0.0.1:9999/stream

      Auto-start at login:
        brew services start aether-witness
        (runs without token auth — bind is localhost-only)

      For token auth with brew services, add to your shell profile:
        launchctl setenv AETHER_TOKEN "$(cat ~/.config/aether/token)"
    EOS
  end

  service do
    run [opt_bin/"witness"]
    keep_alive true
    log_path var/"log/witness.log"
    error_log_path var/"log/witness.log"
  end

  test do
    assert_match "Aether Witness", shell_output("#{bin}/witness --doctor 2>&1", 1)
  end
end
