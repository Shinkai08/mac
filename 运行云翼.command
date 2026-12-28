#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")"
python3 Tools/GenerateYunyiProject.py
xcodebuild -project Yunyi.xcodeproj -scheme Yunyi -configuration Release -derivedDataPath build/YunyiDerived CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO build
APP="build/YunyiDerived/Build/Products/Release/Yunyi.app"
if [[ ! -d "$APP" ]]; then
  echo "没有找到编译好的云翼航空.app"
  exit 1
fi
open "$APP"
echo "已打开云翼航空"
