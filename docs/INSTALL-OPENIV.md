# Install with OpenIV (GTA V Legacy)

## Before you start

This package targets **GTA V Legacy on PC**. Do not edit the vanilla archives.
Use OpenIV's `mods` folder so the originals remain recoverable.

1. Install OpenIV and select **Grand Theft Auto V / Windows**.
2. In **Tools → ASI Manager**, install the ASI Loader and OpenIV.ASI if needed.
3. Make sure `update\update.rpf` has been copied into the `mods` folder.
4. Back up the original `.ytd` files before changing them.

## Import images

The distributable package already contains every finished import-ready PNG under:

```text
screens
```

No scripts, image-generation tools, or build commands are required.

## Import the startup and news screens

In OpenIV, browse to:

```text
mods\update\update.rpf\x64\data\cdimages\scaleform_frontend.rpf
```

Enable **Edit mode**.

For each of these original dictionaries:

- `loadingscreen_startup.ytd`
- `loadingnewsscreenbg0.ytd` through `loadingnewsscreenbg17.ytd`

Open the `.ytd`, select its main background texture, choose **Replace**, and
select the PNG with the same base filename from the included `screens` folder.
Click **Save**.

Important: keep the internal texture entry's original name. A mismatch between
the `.ytd` filename and expected texture name can produce a rainbow placeholder.

## Import the rotating character/background screens

In OpenIV, browse to:

```text
mods\update\update.rpf\x64\data\cdimages\scaleform_platform_pc.rpf
```

Repeat the Texture Editor replacement for:

```text
loadingscreen0.ytd through loadingscreen29.ytd
```

Use the matching PNG for every dictionary, then save.

## Replace the GTA V logo

The enhanced transparent GTBike V mark is:

```text
assets\logo\gtbike-v-logo.png
```

It includes a white separation stroke and thin dark outer keyline so it remains
legible on light and dark backgrounds. It can be imported directly by OpenIV.
For the sharpest result, resize it to
match the dimensions of the existing `gtav_logo` texture before import. Then
browse to:

```text
mods\update\update.rpf\x64\textures\frontend.ytd
```

Open `frontend.ytd`, replace the `gtav_logo` texture, and save. Preserve the
texture name `gtav_logo`.

## Text behavior

The generated backgrounds contain GTBike V captions baked into the artwork.
GTA V can still draw its own loading hints over the screen. Replacing the game's
localized hint strings is deliberately not included because that changes shared
language files and is more update-sensitive than texture replacement.

## Restore / troubleshoot

- To restore, remove the modified archive from `mods` and copy a fresh
  `update.rpf` into `mods`, or re-import the backups.
- Rainbow texture: verify that you replaced the existing texture entry rather
  than adding a newly named entry.
- Black screen or crash: restore the last `.ytd` edited and re-import the PNG
  while preserving its original format and texture name.
- After a Rockstar update, refresh the `mods\update\update.rpf` copy before
  reinstalling the images.
