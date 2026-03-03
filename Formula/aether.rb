class Aether < Formula
  desc "High-speed macOS accessibility tree daemon for AI agents"
  homepage "https://github.com/aetherontap/aether"
  version "0.3.2"

  url "https://github.com/aetherontap/aether/releases/download/v0.3.2/aether-v0.3.2-macos-universal.tar.gz"
  # Replace with actual SHA256 after first release build completes:
  sha256 "PLACEHOLDER"

  depends_on :macos

  def install
    bin.install "aether"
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
      Aether requires macOS Accessibility permission:
        System Settings > Privacy & Security > Accessibility

      Start the daemon:
        AETHER_TOKEN=$(cat ~/.config/aether/token) aether

      Run diagnostics:
        aether --doctor

      Connect a WebSocket client:
        websocat -H "Authorization: Bearer $(cat ~/.config/aether/token)" ws://127.0.0.1:9999/stream

      Auto-start at login:
        brew services start aether
        (runs without token auth — bind is localhost-only)

      For token auth with brew services, add to your shell profile:
        launchctl setenv AETHER_TOKEN "$(cat ~/.config/aether/token)"
    EOS
  end

  service do
    run [opt_bin/"aether"]
    keep_alive true
    log_path var/"log/aether.log"
    error_log_path var/"log/aether.log"
  end

  test do
    assert_match "Aether Doctor", shell_output("#{bin}/aether --doctor 2>&1", 1)
  end
end
