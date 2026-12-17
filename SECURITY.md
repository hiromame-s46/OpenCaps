# Security Policy

OpenCaps runs a small privileged helper (`com.opencaps.helper`) and uses the macOS Accessibility API to filter keyboard events, so security reports are very welcome.

## Supported versions

Only the latest release receives security fixes.

| Version | Supported |
| ------- | --------- |
| 1.0.x   | ✅        |

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Use GitHub's private vulnerability reporting on this repository (the **Security** tab → **Report a vulnerability**), or contact the maintainer privately through GitHub.
Please include:

- affected version and macOS version
- a description of the issue and its impact
- reproduction steps or a proof of concept, if available

You can expect an initial reply within about a week. Please allow time for a fix to be prepared and released before public disclosure.

## Design notes relevant to security

- **Least privilege:** the helper accepts no commands or IPC. It only watches a lease file that the logged-in user can write in place. The helper binary itself, its LaunchDaemon plist, its directory and its logs are owned by `root`.
- **Fail-safe:** sleep is disabled only while the lease file contains `1` and has been updated within the last 4 seconds. If the app quits, crashes, or is force-quit, normal sleep is restored automatically. The helper also restores normal sleep on `SIGTERM`/`SIGINT` and at startup when the lease is stale.
- **No sudoers changes:** unlike some tools, OpenCaps never edits `/etc/sudoers`.
- **No key logging or storage:** the event tap removes the `.maskAlphaShift` flag from keyboard events in memory. It does not record, store, or transmit key codes or typed characters.
- **No network access:** OpenCaps makes no network connections and contains no telemetry. The only external tools it invokes are `/usr/bin/pmset` (helper and status checks) and `/usr/bin/osascript` (to run the bundled helper installation scripts with administrator approval).
- **Notarization:** official release builds are currently ad-hoc signed. Verify the checksum from the release page if you download a binary, or build from source.

## Known limitations

- Ad-hoc signed builds cannot be verified as coming from an identified developer. The app never asks for your Apple ID or any credentials other than the standard macOS administrator prompt when you choose to install the privileged helper.
- The Accessibility permission gives the app the technical ability to observe keyboard events. That capability is used only to strip the Caps Lock modifier flag; the source code is open for review.
