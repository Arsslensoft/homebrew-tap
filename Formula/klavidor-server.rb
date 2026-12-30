class KlavidorServer < Formula
  desc "Self-hosted, end-to-end encrypted server for the Klavidor password manager"
  homepage "https://github.com/Arsslensoft/Klavidor-Server"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Arsslensoft/Klavidor-Server/releases/download/v0.7.1/klavidor-server-0.7.1-aarch64-apple-darwin.tar.gz"
      sha256 "bd21bac83073e1bc871d0a31f1534827529c5b07013aae899b1447820a043ab6"
    end
    on_intel do
      url "https://github.com/Arsslensoft/Klavidor-Server/releases/download/v0.7.1/klavidor-server-0.7.1-x86_64-apple-darwin.tar.gz"
      sha256 "297513bfc561fca1f61aeb4ab6dbf2ab8b5ee13688b1f0524acc378dc2253560"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Arsslensoft/Klavidor-Server/releases/download/v0.7.1/klavidor-server-0.7.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1483fb8c676ba85bd95bb266cd87f76596306a41a497335b0eae2835a15f6139"
    end
    on_intel do
      url "https://github.com/Arsslensoft/Klavidor-Server/releases/download/v0.7.1/klavidor-server-0.7.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "52a5321bc419a730d632c9ec27bf86f4ded1dc7d018f6722fe78937c824de720"
    end
  end

  def install
    bin.install "klavidor-server", "klavidor-cli"
    doc.install "NOTICE", "THIRD-PARTY-NOTICES.txt"

    (buildpath/"kemlock.toml").write <<~TOML
      # The address people open. Klavidor works only over HTTPS, or on this computer itself.
      # With a reverse proxy, set its address before you create accounts: a later change
      # signs every device out.
      domain = "http://localhost:8080"

      # Only this computer, and a reverse proxy on it, can connect.
      address = "127.0.0.1"
      port = 8080
    TOML
    (etc/"klavidor-server").install "kemlock.toml"
  end

  def caveats
    <<~EOS
      Settings: #{etc}/klavidor-server/kemlock.toml
      Data:     #{var}/klavidor-server

      After the first start, open the address and type the setup code. It is in:
        #{var}/log/klavidor-server.log

      Back up #{var}/klavidor-server/server.key apart from the rest of the data.
      If it is lost, people can't sign in any more.

      The project has had no independent security audit yet.
    EOS
  end

  service do
    run opt_bin/"klavidor-server"
    environment_variables KEMLOCK_CONFIG:      etc/"klavidor-server/kemlock.toml",
                          KEMLOCK_DATA_FOLDER: var/"klavidor-server"
    keep_alive true
    working_dir var/"klavidor-server"
    log_path var/"log/klavidor-server.log"
    error_log_path var/"log/klavidor-server.log"
  end

  test do
    port = free_port
    (testpath/"data").mkpath
    pid = spawn({ "KEMLOCK_DATA_FOLDER" => (testpath/"data").to_s, "KEMLOCK_ADDRESS" => "127.0.0.1",
                  "KEMLOCK_PORT" => port.to_s }, bin/"klavidor-server")
    output = shell_output("curl -s --retry 15 --retry-delay 1 --retry-connrefused http://127.0.0.1:#{port}/alive")
    assert_match "ok", output
    assert_match "server-key rotate", shell_output("#{bin}/klavidor-cli help")
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end
