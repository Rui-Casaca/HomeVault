# HomeVault documentation

Guides for HomeVault's Google Drive sync, OAuth/release setup, testing, and
privacy. HomeVault is an Android-only, local-first personal/family inventory
app; Google Drive is used only as optional **encrypted** backup storage.

| Document | What it covers |
|---|---|
| [google_drive_setup.md](google_drive_setup.md) | Enable Drive API, OAuth consent, Android OAuth client, scopes, shared folder, family access |
| [oauth_debug_release_setup.md](oauth_debug_release_setup.md) | Debug vs release signing, SHA-1/SHA-256, `signingReport`, common OAuth errors |
| [internal_testing_checklist.md](internal_testing_checklist.md) | Manual pre-share validation checklist |
| [manual_drive_sync_test_plan.md](manual_drive_sync_test_plan.md) | Publisher/non-publisher/conflict/manifest/delete/retention scenarios |
| [privacy_and_security_notes.md](privacy_and_security_notes.md) | Where data lives, encryption, password vs PIN, limitations |
| [secure_backup_key_and_automation.md](secure_backup_key_and_automation.md) | Phase 16: secure backup-key persistence (Android Keystore), background backups, auto-sync, failure handling, testing |
| [troubleshooting_drive_sync.md](troubleshooting_drive_sync.md) | Sign-in/folder/scope/network/manifest/conflict fixes |
| [release_build_notes.md](release_build_notes.md) | Release keystore + Gradle signing scaffold (no secrets) |
| [release_build_steps.md](release_build_steps.md) | Build release APK/AAB, debug vs release, R8, common errors |
| [release_signing.md](release_signing.md) | Generate keystore, key.properties, register release SHA-1 |
| [real_device_test_checklist.md](real_device_test_checklist.md) | On-device release validation across all features |
| [play_store_prep.md](play_store_prep.md) | Listing copy, permissions, data-safety, assets, pre-submission |

In-app, see **Settings → Google Drive → Diagnostics** for live status and a
readiness checklist.
