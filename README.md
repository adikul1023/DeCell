# DeCell

DeCell is a unified private chatmail ecosystem built from customized forks of ArcaneChat / Chatmail components:

- **[`server/`](server/)** — Self-hosted Chatmail relay (`cmdeploy`, `chatmaild`, strict E2EE & DKIM enforcement) with local push notification proxy support (`notifier.py` -> `http://127.0.0.1:10085/notify`).
- **[`core/`](core/)** — Rust Delta Chat core (`deltachat_ffi` for Android and `deltachat-rpc-server` for TUI/desktop), configured with DeCell branding and the self-hosted push notifier public OpenPGP key.
- **[`android/`](android/)** — DeCell Android client (`com.github.decell`, default relay `dcaccount:chat.reviewbook.biz`) with `gplay` (Firebase FCM + GMS location) and `foss` (no Google Play Services) product flavors.
- **[`arcanechat-tui/`](arcanechat-tui/)** — Lightweight Python terminal UI client (`arcanechat` / `arcanechat-tui`) powered by `deltachat-rpc-server`.
- **[`filtermail/`](filtermail/)** — Incoming E2EE/DKIM enforcement filter source (`cmdeploy` installs pinned `v0.7.7`).
- **[`RSA_AUDIT_NOTES.md`](RSA_AUDIT_NOTES.md)** — Summary of cryptographic algorithms across the deployment and remaining RSA keys.

---

## 1. Server Installation (`server/`)

### Prerequisites
- A **Debian 12/13** server with public IP (and open ports `25`, `80`, `443`, `465`, `587`, `993`; `53`/`3478` if running authoritative DNS / TURN).
- A **Linux/Unix** control machine (or SSH directly onto the server) with `python3`, `python3-dev`, `gcc`, and root/sudo SSH access.
- DNS records pointing your chatmail domain (e.g. `chat.reviewbook.biz`, `www.chat.reviewbook.biz`, `mta-sts.chat.reviewbook.biz`) to the server.

### Setup & Deploy with `cmdeploy`
1. **Bootstrap the Python environment:**
   ```bash
   cd server
   # On Debian/Ubuntu, ensure python3-dev and gcc are installed first:
   # sudo apt update && sudo apt install -y python3-dev python3-venv gcc
   scripts/initenv.sh
   ```

2. **Initialize or review `server/chatmail.ini`:**
   ```bash
   scripts/cmdeploy init chat.example.org
   ```
   Key settings in [`server/chatmail.ini`](server/chatmail.ini):
   - `mail_domain` — Your fully qualified chatmail domain (currently `chat.reviewbook.biz`).
   - `acme_email` / `privacy_mail` — Contact email for Let's Encrypt ACME certificates and privacy policy.
   - `max_mailbox_size`, `max_imap_connections`, `disable_ipv6`.

3. **Deploy services:**
   ```bash
   scripts/cmdeploy run
   ```
   *(If deploying directly on the target host over `localhost`, pass `--ssh-host localhost` where supported or ensure root key-based SSH is configured in `ssh-agent`.)*

4. **Verify DNS, service health, and end-to-end checks:**
   ```bash
   scripts/cmdeploy dns
   scripts/cmdeploy status
   scripts/cmdeploy test
   ```

### Self-Hosted Push Proxy (`decell-notifier`, optional for Android `gplay`)
In [`server/chatmaild/src/chatmaild/notifier.py`](server/chatmaild/src/chatmaild/notifier.py), `chatmail-metadata` posts OpenPGP-encrypted device tokens to `http://127.0.0.1:10085/notify`:
1. Generate an OpenPGP keypair on the server (EdDSA + ECDH) and put the public key into `NOTIFIERS_PUBLIC_KEY` in [`core/src/push.rs`](core/src/push.rs) before building `core/`.
2. Place your Firebase Admin SDK service account JSON on the server (e.g. `/etc/decell-notifier/firebase-adminsdk.json`, `0600` owned by `vmail:vmail`).
3. Run your local notifier daemon on `127.0.0.1:10085/notify` to decrypt `openpgp:` payloads and forward data-only FCM HTTP v1 messages to Firebase.

---

## 2. Building the Android App (`core/` + `android/`)

> **Note:** A prebuilt `arm64-v8a` `libnative-utils.so` works for pure Java/XML/Gradle rebuilds, while changes to [`core/`](core/) require recompiling the Rust/NDK native library.

### A. Compile Native Core (`libnative-utils.so`, when modifying `core/`)
Requires **Linux/macOS**, **Rustup** (with targets in [`android/scripts/rust-toolchain`](android/scripts/rust-toolchain)), and the **Android NDK** (`ANDROID_NDK_ROOT` set to NDK `27.0.12077973`):

```bash
# Add required Android Rust target(s)
rustup target add aarch64-linux-android

# Link core/ if android/jni/deltachat-core-rust is empty
rm -rf android/jni/deltachat-core-rust
ln -s ../../core android/jni/deltachat-core-rust

# Build release native library for arm64-v8a (omit arg for all ABIs, or add --debug first)
cd android
scripts/ndk-make.sh arm64-v8a
```

### B. Configure Local Android Secrets & Signing (Gitignored)
Because secrets and machine-specific files are excluded by `.gitignore`, set these up locally before building:

1. **Android SDK path** in `android/local.properties`:
   ```properties
   sdk.dir=C:\\Users\\<user>\\AppData\\Local\\Android\\Sdk
   ```

2. **Firebase config** (required for `gplay` flavor):
   - Download `google-services.json` from Firebase Console for application ID `com.github.decell` and save it at `android/google-services.json`.

3. **Release keystore** (ECDSA P-256 recommended, avoids RSA-2048):
   ```bash
   keytool -genkeypair -v \
     -keystore android/decell-release.keystore \
     -storetype PKCS12 \
     -alias decell \
     -keyalg EC -groupname secp256r1 -sigalg SHA256withECDSA \
     -validity 10000 \
     -dname "CN=DeCell, OU=App, O=ReviewBook, L=Bhopal, ST=MP, C=IN"
   ```

4. **Gradle signing properties** in `~/.gradle/gradle.properties` (`%USERPROFILE%\.gradle\gradle.properties` on Windows):
   ```properties
   DC_RELEASE_STORE_FILE=D:/My projects/ArcaneChat/android/decell-release.keystore
   DC_RELEASE_STORE_PASSWORD=<store-password>
   DC_RELEASE_KEY_ALIAS_GPLAY=decell
   DC_RELEASE_KEY_ALIAS_FDROID=decell
   DC_RELEASE_KEY_PASSWORD=<key-password>
   ```

### C. Build & Verify APK
[`android/gradle.properties`](android/gradle.properties) defaults `ABI_FILTER=arm64-v8a` (remove that line to build universal / multi-ABI APKs).

- **Build `gplay` release** (Firebase FCM push + Play Services location):
  - Windows PowerShell:
    ```powershell
    cd android
    .\gradlew.bat assembleGplayRelease --no-daemon
    ```
  - Linux / macOS:
    ```bash
    cd android
    ./gradlew assembleGplayRelease --no-daemon
    ```
  Output: `android/build/outputs/apk/gplay/release/DeCell-gplay-arm64-v8a-2.69.0.apk`

- **Build `foss` release** (zero Google/Firebase dependencies; uses foreground KeepAlive / UnifiedPush):
  ```bash
  ./gradlew assembleFossRelease --no-daemon
  ```

- **Verify APK signature:**
  ```bash
  apksigner verify -v --print-certs android/build/outputs/apk/gplay/release/DeCell-gplay-arm64-v8a-2.69.0.apk
  ```

---

## 3. Building & Using the TUI Client (`arcanechat-tui/`)

> **Platform note:** `arcanechat-tui` uses `urwid` / ncurses (`Operating System :: POSIX`), so run it on Linux/macOS/WSL.

### Build & Install from Source
1. **Build and install `deltachat-rpc-server` from this repo's `core/`:**
   ```bash
   cd core
   cargo install --locked --path deltachat-rpc-server
   ```
   Ensure `~/.cargo/bin` is on your `PATH` (check with `deltachat-rpc-server --version`).

2. **Install `arcanechat-tui` from local source:**
   ```bash
   cd arcanechat-tui
   pip install -e .
   ```
   *(Alternatively, `pip install -e ".[full]"` installs the upstream PyPI `deltachat-rpc-server` automatically instead of compiling `core/`.)*

### Using the TUI
1. **Create or configure an account** (works with your self-hosted relay):
   ```bash
   arcanechat init <user>@chat.reviewbook.biz <password>
   ```
   Or import an existing backup / use an existing Delta Chat profile directory:
   ```bash
   arcanechat import path/to/backup.tar
   arcanechat -f ~/.config/DeltaChat/
   ```

2. **Start the terminal client:**
   ```bash
   arcanechat
   # or: arcanechat-tui / python3 -m arcanechat_tui
   ```

3. **Useful CLI options:**
   - `--account <addr>` (`-a`) — Open a specific account.
   - `--program-folder <dir>` (`-f`) — Custom config/accounts directory.
   - `--log debug|info|warning|error|disabled` — Set log level.
   - `arcanechat --help` — Show all subcommands (`init`, `import`, `config`).

4. **Default Shortcuts:**
   - `Enter` — Send message
   - `Meta` + `Enter` — Insert newline
   - `Meta` + `Up` / `Meta` + `Down` — Switch to previous/next chat
   - `Esc` — Leave message composer back to chat list
   - `q` — Quit

---

## Security & Ignored Files

The root [`.gitignore`](.gitignore) excludes all sensitive credentials and local build artifacts (`*.pem`, `google-services.json`, `*firebase-adminsdk*.json`, `*.keystore`, `*.jks`, `local.properties`, `*.apk`, `*.so`, `target/`, etc.) so secrets are never pushed to version control.
