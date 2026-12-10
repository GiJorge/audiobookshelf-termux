#!/data/data/com.termux/files/usr/bin/bash
# Usage: add-library.sh USERNAME PASSWORD /path/to/audiobooks [Library name]
set -e
USER="$1"; PASS="$2"; FOLDER="$3"; NAME="${4:-Audiobooks}"
[ -z "$USER" ] || [ -z "$PASS" ] || [ -z "$FOLDER" ] && { echo "Usage: $0 USER PASS /folder [name]"; exit 1; }
[ -d "$FOLDER" ] || { echo "Folder not found: $FOLDER"; exit 1; }

URL="http://localhost:13378"
LOGIN=$(curl -s -X POST "$URL/login" -H "Content-Type: application/json" -H "x-return-tokens: true" \
  -d "{\"username\":\"$USER\",\"password\":\"$PASS\"}")
TOKEN=$(echo "$LOGIN" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const j=JSON.parse(s);const u=j.user||{};console.log(u.accessToken||u.token||"")})')
[ -n "$TOKEN" ] || { echo "Login failed. Response: $LOGIN"; exit 1; }

curl -s -X POST "$URL/api/libraries" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d "{\"name\":\"$NAME\",\"mediaType\":\"book\",\"folders\":[{\"fullPath\":\"$FOLDER\"}],\"provider\":\"audible\"}"
echo
