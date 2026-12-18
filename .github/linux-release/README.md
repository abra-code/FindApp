# Temporary copies of AppletBuilder's Linux release scripts

`make-applet-linux-release.sh` and `make-applet-archive.sh` are copies from the OMC repository (`Distribution/AppletBuilder.app/Contents/Resources/Linux/`). The Command Workshop 6.0.0 AppletBuilder does not have the release script, nor `make-applet-archive.sh --download-checksums`, which the release script uses.

The Release workflow (`.github/workflows/release.yml`) puts these copies into the AppletBuilder it downloads before it makes the archives. Once Find is built with a Command Workshop release that ships them (6.0.1 or later), delete this folder and the lines of the workflow's "Install AppletBuilder" step that copy these scripts.

Do not change the copies here: fix the scripts in OMC and copy them again.
