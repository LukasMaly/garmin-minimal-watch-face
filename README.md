# Minimal

A minimalist Garmin Connect IQ watch face for the **Fenix 8 47mm** (AMOLED): just the time.

<p align="center"><img src="docs/screenshot.png" width="360" alt="Minimal watch face on a Fenix 8 47mm (simulator)"></p>

- **Time:** 24-hour, with no leading zero on the hour. Inspired by the watch face of Garmin's **Sleep focus mode** (*Focus Modes → Sleep*): the font, size and position match it pixel for pixel (Garmin's Bionic typeface), but with filled digits instead of outlines.
- **Look:** white on black only. No seconds, no animation, no sensors, no network. It redraws once a minute.
- **Always-on mode:** the same layout, with every other pixel row switched off, alternating each minute, for AMOLED burn-in protection.

## Build

Requires Java and the Connect IQ SDK with the **fēnix® 8 47mm** device (install both through Garmin's *SDK Manager*), plus a developer key:

```bash
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out ~/.garmin/developer_key.der -nocrypt
```

```bash
SDK="$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks/<your-sdk-folder>"
"$SDK/bin/monkeyc" -f monkey.jungle -d fenix847mm -o bin/Minimal.prg -y ~/.garmin/developer_key.der -r
```

To try it in the simulator, run `"$SDK/bin/connectiq" &`, then `"$SDK/bin/monkeydo" bin/Minimal.prg fenix847mm`.

## Install

macOS can't see the Fenix 8 in Finder, because it connects over MTP. To install:

1. Quit Garmin Express, connect the watch with USB and open **OpenMTP**.
2. Copy `bin/Minimal.prg` into `GARMIN/Apps/`.
3. Unplug the watch. Long-press the watch face, choose **Watch Face**, then pick **Minimal**.

To remove it, delete `Minimal.prg` from `GARMIN/Apps/`.
