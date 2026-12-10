#!/data/data/com.termux/files/usr/bin/bash
# Usage: add-library.sh USERNAME PASSWORD /path/to/audiobooks [Library name]
# Tip: single-quote the password so the shell leaves special characters alone:
#   add-library.sh jo 'p@ss"word!' ~/storage/shared/Audiobooks
set -e
USER_NAME="$1"; PASS="$2"; FOLDER="$3"; NAME="${4:-Audiobooks}"
if [ -z "$USER_NAME" ] || [ -z "$PASS" ] || [ -z "$FOLDER" ]; then
  echo "Usage: $0 USER 'PASS' /folder [name]"; exit 1
fi
[ -d "$FOLDER" ] || { echo "Folder not found: $FOLDER"; exit 1; }
FOLDER="$(cd "$FOLDER" && pwd -P)"   # resolve ~ and symlinks to a real absolute path

URL="http://localhost:13378"
export USER_NAME PASS FOLDER NAME

LOGIN_BODY=$(node -e 'console.log(JSON.stringify({username:process.env.USER_NAME,password:process.env.PASS}))')
LOGIN=$(curl -s -X POST "$URL/login" -H "Content-Type: application/json" -H "x-return-tokens: true" -d "$LOGIN_BODY")

TOKEN=$(printf '%s' "$LOGIN" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{const j=JSON.parse(s);const u=j.user||{};console.log(u.accessToken||u.token||"")}catch(e){console.log("")}})')
[ -n "$TOKEN" ] || { echo "Login failed. Response: $LOGIN"; exit 1; }

LIB_BODY=$(node -e 'console.log(JSON.stringify({name:process.env.NAME,mediaType:"book",folders:[{fullPath:process.env.FOLDER}],provider:"audible",settings:{disableWatcher:true}}))')
curl -s -X POST "$URL/api/libraries" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d "$LIB_BODY"
echo
