#!/bin/sh
# 챙김이 한 줄 설치 (맥 · 리눅스)
#   curl -fsSL https://chaenggim.doroha.co.kr/i | sh   (→ GitHub zio4272/chaenggim-releases 최신 install.sh)
# 실행 파일 하나를 ~/.chaenggim/bin 에 받고, ~/.local/bin/chaenggim 으로 부를 수 있게 한다.
# 이어서 연결 코드(6자리)까지 찍는다 — 폰에 넣으면 연결되고 이 PC 의 AI 에 챙김이를 다 붙인다.
set -eu

BASE="${CHAENGGIM_DOWNLOAD_BASE:-https://github.com/zio4272/chaenggim-releases/releases/latest/download}"
DIR="$HOME/.chaenggim/bin"
BIN="$DIR/chaenggim"

case "$(uname -s)" in
  Darwin) os=darwin ;;
  Linux) os=linux ;;
  *) echo "챙김이: 이 OS 는 아직 안 돼 ($(uname -s)). 윈도우는 install.ps1 을 써 줘" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  arm64|aarch64) arch=arm64 ;;
  x86_64|amd64) arch=x64 ;;
  *) echo "챙김이: 이 CPU 는 아직 안 돼 ($(uname -m))" >&2; exit 1 ;;
esac
# 인텔 맥에서 로제타로 돌면 uname 이 x86_64 지만 M칩이면 arm64 를 받는다
if [ "$os" = darwin ] && [ "$arch" = x64 ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = 1 ]; then arch=arm64; fi

file="chaenggim-$os-$arch"
# ~/.chaenggim 엔 대화 턴(inbox)·설정·연결 정보가 들어간다 — 나만 읽게 700 (보안 점검 A4)
mkdir -p "$DIR"
chmod 700 "$HOME/.chaenggim"
tmp="$(mktemp "$DIR/.download.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

echo "챙김이 받는 중 ($os-$arch)…"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$BASE/$file" -o "$tmp"
  sums="$(curl -fsSL "$BASE/SHA256SUMS" || true)"
else
  wget -qO "$tmp" "$BASE/$file"
  sums="$(wget -qO- "$BASE/SHA256SUMS" || true)"
fi

# 받은 파일이 올린 것과 같은지. 목록을 못 받았거나 이 파일이 없으면 설치하지 않는다 (보안 점검 A3)
want="$(printf '%s\n' "$sums" | awk -v f="$file" '$2==f{print $1}')"
if [ -z "$want" ]; then echo "챙김이: 확인용 체크섬을 못 받았어. 인터넷 확인하고 다시 해 줘" >&2; exit 1; fi
if command -v shasum >/dev/null 2>&1; then got="$(shasum -a 256 "$tmp" | awk '{print $1}')"; else got="$(sha256sum "$tmp" | awk '{print $1}')"; fi
if [ "$want" != "$got" ]; then echo "챙김이: 받은 파일이 깨졌어. 다시 해 줘" >&2; exit 1; fi

chmod +x "$tmp"
mv -f "$tmp" "$BIN"
trap - EXIT

# chaenggim 으로 부를 수 있게 ~/.local/bin 에 링크 (PATH 에 없으면 셸 설정에 한 줄)
mkdir -p "$HOME/.local/bin"
ln -sf "$BIN" "$HOME/.local/bin/chaenggim"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *)
    for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.profile"; do
      if [ -f "$rc" ] && ! grep -q '.local/bin' "$rc"; then printf '\n# 챙김이\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"; fi
    done
    ;;
esac

echo "✓ 챙김이 설치 끝: $BIN"
# 이어서 연결: 6자리 코드를 찍고 바로 끝낸다 (AI 가 대신 돌려도 코드를 보여줄 수 있게). 기다리기 · AI 훅 걸기는 뒤에서.
# 이미 연결된 기기면 건너뛴다
exec "$BIN" login --if-new --detach
