# Minimal

A minimalist Garmin Connect IQ watch face for the **Fenix 8 47mm** (AMOLED): just the time.

<table>
<tr>
<td align="center"><img src="docs/screenshot.png" width="360" alt="Minimal (Large) watch face on a Fenix 8 47mm (simulator)"><br><b>Minimal</b> (Large)</td>
<td align="center"><img src="docs/screenshot-small.png" width="360" alt="Minimal Small watch face on a Fenix 8 47mm (simulator)"><br><b>Minimal Small</b></td>
</tr>
</table>

Two variants are available as separate watch faces:

- **Minimal** (Large): Inspired by the watch face of Garmin's **Sleep focus mode** (*Focus Modes → Sleep*). Bionic Bold, 103 px digits, filled instead of outlined.
- **Minimal Small**: Inspired by Garmin's **Battery Saver** mode (*Settings → Power Manager → Battery Saver*). Bionic Medium, 78 px digits, matching the default watch face shown during battery saver pixel for pixel.

Both variants:

- **Time:** 24-hour, with no leading zero on the hour. Font, size and position match the respective Garmin face pixel for pixel (Garmin's Bionic typeface).
- **Look:** white on black only. No seconds, no animation, no sensors, no network. Redraws once a minute.
- **Always-on mode:** the same layout, with every other pixel row switched off, alternating each minute, for AMOLED burn-in protection.

## Build

Requires Java and the Connect IQ SDK with the **fēnix® 8 47mm** device (install both through Garmin's *SDK Manager*), plus a developer key:

```bash
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out ~/.garmin/developer_key.der -nocrypt
```

The size variant is selected by the `USE_SMALL` constant in `source/MinimalView.mc`:

```bash
SDK="$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks/<your-sdk-folder>"

# Large variant (USE_SMALL = false)
"$SDK/bin/monkeyc" -f monkey.jungle -d fenix847mm -o bin/MinimalLarge.prg -y ~/.garmin/developer_key.der -r

# Small variant (USE_SMALL = true)
"$SDK/bin/monkeyc" -f monkey-small.jungle -d fenix847mm -o bin/MinimalSmall.prg -y ~/.garmin/developer_key.der -r
```

To try either in the simulator, run `"$SDK/bin/connectiq" &`, then `"$SDK/bin/monkeydo" bin/MinimalLarge.prg fenix847mm` (or `MinimalSmall.prg`).

## Install

macOS can't see the Fenix 8 in Finder, because it connects over MTP. To install:

1. Quit Garmin Express, connect the watch with USB and open **OpenMTP**.
2. Copy `bin/MinimalLarge.prg` and/or `bin/MinimalSmall.prg` into `GARMIN/Apps/`.
3. Unplug the watch. Long-press the watch face, choose **Watch Face**, then pick **Minimal** or **Minimal Small**.

The two variants have different app IDs, so both can be installed side by side.

To remove either, delete the corresponding `.prg` from `GARMIN/Apps/`.
