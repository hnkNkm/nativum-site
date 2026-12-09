#!/usr/bin/env sh
# ローカル確認用サーバー (flake ビルド成果物を 127.0.0.1 限定で配信)
# upstream nativum 1cf55ff (fix #47) に倣い localhost のみバインド (バインドは flake apps.serve 側で指定)
# 使い方: ./serve.sh [port]   → http://localhost:8000
set -eu
exec nix run .#serve -- "${1:-8000}"
