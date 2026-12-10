#!/data/data/com.termux/files/usr/bin/bash
# Unofficial Audiobookshelf installer for Termux (arm64)
set -e

ABS_TAG="v2.38.0"
REPO="GiJorge/audiobookshelf-termux"
ASSET="client-dist-${ABS_TAG}.tar.gz"
ASSET_SHA256="799c3c8ae2db1b82e084bbc9245b203dabdefd76bd8026ca422c6fc4d80a46f7"
DIR="$HOME/audiobookshelf"

if [ -z "$PREFIX" ] || [ ! -d "$PREFIX/bin" ]; then
  echo "This script must be run inside Termux."; exit 1
fi
if [ "$(uname -m)" != "aarch64" ]; then
  echo "Only arm64 (aarch64) is supported. Detected: $(uname -m)"; exit 1
fi
if [ -d "$DIR" ]; then
  echo "$DIR already exists. Move or delete it first, then rerun."; exit 1
fi

echo "==> Installing packages"
pkg update -y && pkg upgrade -y
pkg install -y git nodejs-lts python make clang binutils pkg-config ffmpeg libsqlite curl
pip install setuptools --break-system-packages || true

echo "==> Configuring node-gyp for Android"
mkdir -p ~/.gyp
echo "{'variables':{'android_ndk_path':''}}" > ~/.gyp/include.gypi

echo "==> Cloning Audiobookshelf $ABS_TAG"
git clone --branch "$ABS_TAG" --depth 1 https://github.com/advplyr/audiobookshelf.git "$DIR"
cd "$DIR"

echo "==> Patching ffmpeg version check (Termux ships a newer ffmpeg)"
sed -i "s/\['5.1'\]/['5.1', '9.']/" server/managers/BinaryManager.js
grep -n "'ffmpeg'\|'ffprobe'" server/managers/BinaryManager.js | grep -q "9\." \
  || { echo "Patch did not apply. ABS source changed?"; exit 1; }

echo "==> Installing server dependencies"
npm ci --omit=dev --ignore-scripts

echo "==> Compiling sqlite3 (this can take 10-20 minutes, keep the screen on)"
termux-wake-lock || true
cd node_modules/sqlite3
npm_config_jobs=2 CXXFLAGS="-std=c++20" npx node-gyp rebuild --nodedir="$PREFIX"
cd "$DIR"
node -e "require('sqlite3')" || { echo "sqlite3 failed to load"; exit 1; }

echo "==> Downloading prebuilt web client"
curl -fL -o "$HOME/$ASSET" "https://github.com/$REPO/releases/download/$ABS_TAG/$ASSET"
echo "$ASSET_SHA256  $HOME/$ASSET" | sha256sum -c - \
  || { echo "Checksum mismatch, aborting."; exit 1; }
tar -xzf "$HOME/$ASSET" -C "$DIR/client"
rm -f "$HOME/$ASSET"
[ -f "$DIR/client/dist/index.html" ] || { echo "Client files missing"; exit 1; }

echo "==> Creating start script"
mkdir -p ~/abs/config ~/abs/metadata ~/abs/audiobooks
cat > ~/abs/start.sh <<EOF
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
export PORT=13378
export HOST=0.0.0.0
export CONFIG_PATH=\$HOME/abs/config
export METADATA_PATH=\$HOME/abs/metadata
export FFMPEG_PATH=\$PREFIX/bin/ffmpeg
export FFPROBE_PATH=\$PREFIX/bin/ffprobe
cd $DIR
exec node index.js
EOF
chmod +x ~/abs/start.sh

echo
echo "Done. Start the server with:  ~/abs/start.sh"
echo "Then open http://localhost:13378"
