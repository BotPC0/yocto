SUMMARY = "Custom application packages for FRDM-i.MX93"
DESCRIPTION = "Rust app, audio stack, Python utilities, CAN tools, USB utilities."
LICENSE = "MIT"

# This packagegroup pulls in runtime packages that may be dynamically renamed by
# the package backend. Set this before inheriting packagegroup so it does not
# become allarch.
PACKAGE_ARCH = "${MACHINE_ARCH}"

inherit packagegroup

# ── Core applications ──────────────────────────────────────────────────────
# zeroclaw: your custom Rust application (recipe in recipes-apps/zeroclaw/)
RDEPENDS:${PN} = ""
RDEPENDS:${PN}:append = " \
    zeroclaw \
"

# ── Audio stack (USB dongle + ALSA) ────────────────────────────────────────
# alsa-lib     : libasound.so — Rust cpal/rodio link against this at runtime
# alsa-utils   : aplay, arecord, alsamixer — essential for testing the dongle
# alsa-plugins : dmix/dsnoop plugins; needed for multi-app audio sharing
# libsndfile1  : WAV/FLAC decode; pulled by rodio/hound if used
# libopus      : Opus codec; useful for streaming audio to/from cloud API
# openssl      : libopenssl — HTTPS calls from ZeroClaw to speech/LLM APIs
# libgcc       : runtime support lib (already present but explicit is safer)
#
# USB audio dongle: the snd-usb-audio kernel module is already compiled into
# linux-imx defaults. No extra kernel config needed. The dongle will appear
# as hw:1,0 or hw:2,0 in ALSA (/proc/asound/cards to check).
#
# NOTE: Rust crates (cpal, rodio, hound, reqwest, tokio) are compiled INTO
# the ZeroClaw binary at Cargo build time — they do NOT need to be installed
# on the board. Only these system .so files need to be present at runtime.
RDEPENDS:${PN}:append = " \
    alsa-lib \
    alsa-utils \
    alsa-plugins \
    libsndfile1 \
    libopus \
"

# ── CAN bus tools ──────────────────────────────────────────────────────────
# can-utils: candump, cansend, canbusload, canplayer, canfdtest
# Quick test: ip link set can0 up type can bitrate 500000 && candump can0
RDEPENDS:${PN}:append = " \
    can-utils \
"

# ── USB tools ───────────────────────────────────────────────────────────────
# usbutils: lsusb, usb-devices
RDEPENDS:${PN}:append = " \
    usbutils \
"

# ── Browser (heavy — requires 12+ GB build RAM, 2-4 h compile time) ────────
# Needs: meta-browser layer in nxp-layers.yaml (pinned to NXP release SHA)
# Runs as Wayland client. Comment out if you don't need a browser on the board.
# RDEPENDS:${PN}:append = " \
#     chromium-ozone-wayland \
# "

# ── Useful Python companions for on-board scripting ─────────────────────────
# python3-pip is included so you can `pip install` at runtime during development.
# Once a package is proven, write a proper .bb recipe for production builds.
#
# python3-multiprocessing and python3-xmlrpc are stdlib modules that Yocto
# strips by default but are required by openwakeword and pip respectively.
RDEPENDS:${PN}:append = " \
    git \
    python3 \
    python3-pip \
    python3-requests \
    python3-flask \
    python3-pyyaml \
    python3-multiprocessing \
    python3-xmlrpc \
    python3-numpy \
"

# ── Voice Companion Client ───────────────────────────────────────────────────
# The voice pipeline services (voice-client, ollama-proxy, zeroclaw-config,
# openwakeword-pip) are kept out of this packagegroup.
# deploye them separately via board setup scripts (scripts/board/setup-board.sh)
# Capture/playback go through arecord/aplay (alsa-utils, declared above).
# These Python stdlib sub-packages must be explicit so a clean image build
# always includes them (they may not be pulled as transitive deps otherwise).
#
#   python3-audio       : wave module  — WAV header read/write
#   python3-math        : math module  — math.sqrt for RMS VAD
#   python3-shell       : subprocess   — spawn arecord/aplay
#   python3-threading   : threading    — used internally by requests/urllib3
#   python3-compression : gzip/zlib    — requests uses these for HTTP compression
#   python3-io          : io.BytesIO   — in-memory byte streams
#   python3-codecs      : codec lookup — requests charset handling
#   python3-netclient   : urllib.request, http.client — fallback HTTP if requests absent
#   python3-datetime    : datetime     — logging / timestamp helpers
RDEPENDS:${PN}:append = " \
    python3-audio \
    python3-math \
    python3-shell \
    python3-threading \
    python3-compression \
    python3-io \
    python3-codecs \
    python3-netclient \
    python3-datetime \
    python3-misc \
    mpg123 \
"
