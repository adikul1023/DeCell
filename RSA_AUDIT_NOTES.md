# DeCell Cryptographic & RSA Audit Notes

Last checked: 2026-12-01

## 1. Migrated Away From RSA
- **Android APK Release Keystore (`android/decell-release.keystore`)**
  - **Status:** Replaced RSA-2048 keystore with **256-bit EC (`secp256r1`, `SHA256withECDSA`)**.
  - **Certificate DN:** `CN=DeCell, OU=App, O=ReviewBook, L=Bhopal, ST=MP, C=IN`
  - **Certificate SHA-256:** `8efca75f34d201e958c56f81c87c413ae18e52ab0dae0b14770cdafb062f1d8f`
  - **Verified APK:** `android/build/outputs/apk/gplay/release/DeCell-gplay-arm64-v8a-2.69.0.apk` (`Signer #1 key algorithm: EC`, `256` bits, v1 + v2 signatures verified).
  - **Note:** Existing devices with an older RSA-signed DeCell APK installed must uninstall the old APK before installing this ECDSA-signed APK.

## 2. Already Non-RSA (No Action Needed)
- **End-to-End Message Encryption (`core/src/pgp.rs`):** Generates **Ed25519** (`Ed25519Legacy`) signing + **Curve25519** (`ECDH(Curve25519Legacy)`) encryption keys.
- **Push Notification Token Encryption (`/etc/decell-notifier/public.asc` & `core/src/push.rs`):** **EdDSA** primary key (`algo=22`) + **ECDH** encryption subkey (`algo=18`).
- **Server TLS (`chat.reviewbook.biz` on ports `443`, `993`, `465`, `25`, `143`, `587`):** **ECDSA P-256** (`ecdsa-with-SHA384`), configured in `server/cmdeploy/src/cmdeploy/acmetool/target.yaml.j2`.
- **EC2 SSH Host Primary Keys (`/etc/ssh/`):** **ED25519** (`256`) and **ECDSA** (`256`) host keys are active.

## 3. Remaining RSA Occurrences (Kept As-Is For Now)
1. **AWS EC2 SSH Admin Key (`Capstone-2.pem` & EC2 RSA host key)**
   - **Algorithm/Size:** `Capstone-2.pem` is **RSA 2048**; EC2 also has `/etc/ssh/ssh_host_rsa_key.pub` (**RSA 3072**) alongside ED25519/ECDSA host keys.
   - **Follow-up when ready:** Generate an `ed25519` SSH keypair (`ssh-keygen -t ed25519`), add it to `~admin/.ssh/authorized_keys` on `13.203.74.176`, test login, remove the RSA key from `authorized_keys`, and optionally remove `ssh_host_rsa_key` from `sshd_config`.

2. **Server Outbound Email DKIM Key (`/etc/dkimkeys/opendkim.private` on EC2)**
   - **Algorithm/Size:** **RSA 2048** (`opendkim-genkey`), configured in `server/cmdeploy/src/cmdeploy/opendkim/deployer.py` and `server/cmdeploy/src/cmdeploy/remote/rdns.py` (`v=DKIM1;k=rsa;...`).
   - **Follow-up note:** Email federation relies on RSA DKIM for broad compatibility with external mail servers. Upgrading to RSA-4096 requires updating the DNS TXT record (`opendkim._domainkey.chat.reviewbook.biz`) and `cmdeploy` DKIM handling; Ed25519 DKIM (`k=ed25519`) is not supported out of the box by OpenDKIM / `cmdeploy`.

3. **Firebase Admin SDK Service Account (`decell-44540-firebase-adminsdk-fbsvc-6551dc083f.json` & `/etc/decell-notifier/firebase-adminsdk.json` on EC2)**
   - **Algorithm/Size:** **RSA 2048** PKCS#8 private key (Google Cloud IAM default format).
   - **Usage:** Server-to-server RS256 OAuth2 JWT signing by `decell-notifier` on EC2 against `oauth2.googleapis.com/token` for FCM v1 delivery (not exposed to clients).

4. **Unused Dovecot Package Snakeoil Cert (`/etc/dovecot/private/dovecot.pem` on EC2)**
   - **Algorithm/Size:** **RSA 2048** (`Subject: CN=ip-172-31-12-158`).
   - **Status:** Unused in live traffic; ports `993` and `143` serve the ECDSA P-256 ACME certificate for `chat.reviewbook.biz`.

5. **Legacy Peer / Third-Party Compatibility Code (`core/`)**
   - `core/src/net/tls.rs`: Falls back to `native_tls` only for unencrypted/custom TLS servers with legacy 1024-bit RSA certs.
   - `core/src/pgp/`: Can still parse/ignore external legacy RSA OpenPGP keys received from non-Chatmail peers.
