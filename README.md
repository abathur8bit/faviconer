Command line application for creating favicon files from a single
source file. Typically the source file will be a larger version, like 
512x512 or 1024x1024. 

This utility will create png files in 16x16, 32x32, 48x48, 64x64 sizes, and an `ico` 
file with those sizes in it. It also creates android chrome and apple touch icons.

Example of creating favicons from a large image:

```
C:> faviconer -i logo-1024x1024.webp
Wrote ./favicon-16x16.png
Wrote ./favicon-32x32.png
Wrote ./favicon-48x48.png
Wrote ./favicon-64x64.png
Wrote ./favicon.ico
Wrote ./apple-touch-icon.png
Wrote ./android-chrome-192x192.png
Wrote ./android-chrome-512x512.png
Wrote ./site.webmanifest
```

Example showing contents of an icon file:

```
C:> faviconer --list-ico favicon.ico -i favicon.ico
ICO file: favicon.ico
Type: IcoType.ico
Canvas: 0x0
Frames: 4

[1] stored=16x16 bits=32 bytes=10603 decoded=16x16
[2] stored=32x32 bits=32 bytes=1762 decoded=32x32
[3] stored=48x48 bits=32 bytes=3117 decoded=48x48
[4] stored=64x64 bits=32 bytes=5013 decoded=64x64
```

Usage:

```
C:> faviconer --help
Generate favicon, app icons, and a web manifest.
Version 1.0.0+9

Homepage: https://weatheredhiker.com/pages/faviconer.html
Source  : https://github.com/abathur8bit/faviconer
Issues  : https://github.com/abathur8bit/faviconer/issues

Usage: faviconer --input <file> [options]

-i, --input                    Source image path (.png, .jpg, .jpeg, .webp, or .ico for --list-ico)
-o, --output-dir               Directory to write generated files into
                               (defaults to ".")
-n, --name                     Base filename for favicon outputs
                               (defaults to "favicon")
    --[no-]trim-transparent    Trim transparent edges before resizing
    --[no-]crop-square         Crop to a square instead of fitting inside a transparent square
    --background               Background color: transparent or hex like FFFFFF / FFFFFFFF
                               (defaults to "transparent")
    --[no-]manifest            Generate site.webmanifest
                               (defaults to on)
    --app-name                 Name used in site.webmanifest
                               (defaults to "App")
    --theme-color              Theme color used in site.webmanifest
                               (defaults to "#ffffff")
    --background-color         Background color used in site.webmanifest
                               (defaults to "#ffffff")
    --[no-]list-ico            List the images stored inside an existing .ico file
-h, --help                     Show usage

Examples:
  faviconer --input logo.webp --output-dir build/icons --app-name "Your app"
  faviconer --input logo.png --crop-square --background FFFFFF

Suggested favicon entries in html:
<link rel="icon" type="image/png" sizes="16x16" href="/favicon-16x16.png">
<link rel="icon" type="image/png" sizes="32x32" href="/favicon-32x32.png">
<link rel="icon" type="image/png" sizes="48x48" href="/favicon-48x48.png">
<link rel="icon" type="image/png" sizes="64x64" href="/favicon-64x64.png">
<link rel="icon" href="/favicon.ico">
<link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png">
<link rel="manifest" href="/site.webmanifest">
```

