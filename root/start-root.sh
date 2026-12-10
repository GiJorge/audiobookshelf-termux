#!/data/data/com.termux/files/usr/bin/bash
export HOME=/data/data/com.termux/files/home
export PREFIX=/data/data/com.termux/files/usr
export PATH=$PREFIX/bin:$PATH
export LD_LIBRARY_PATH=$PREFIX/lib
export TMPDIR=$PREFIX/tmp
export PORT=13378 HOST=0.0.0.0
export CONFIG_PATH=$HOME/abs/config METADATA_PATH=$HOME/abs/metadata
export FFMPEG_PATH=$PREFIX/bin/ffmpeg FFPROBE_PATH=$PREFIX/bin/ffprobe
cd $HOME/audiobookshelf
exec node index.js
