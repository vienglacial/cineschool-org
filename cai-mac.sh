#!/bin/bash
# Cài CineSchool.ORG trên Mac bằng một dòng lệnh (dán vào Terminal):
#
#   curl -fsSL https://raw.githubusercontent.com/vienglacial/cineschool-org/main/cai-mac.sh | bash
#
# Lệnh tự chọn đúng bản cho chip của máy, tải về, kiểm tra file, cài vào Applications rồi mở app.
# Vì sao không tải bằng trình duyệt: app chưa có chữ ký của Apple, file tải bằng trình duyệt bị macOS
# gắn nhãn "từ Internet" và chặn lại ("app bị hỏng"). File tải bằng lệnh này không bị gắn nhãn đó.
#
# File này sinh tự động từ mã nguồn của app mỗi lần phát hành — đừng sửa trực tiếp ở đây.
#
# LUẬT KHI SỬA: biến nằm trong chuỗi LUÔN viết ${ten} có ngoặc nhọn. bash 3.2 của macOS coi byte đầu của
# chữ có dấu / ký tự "…" đứng sát sau $ten là một phần tên biến → "unbound variable", lệnh dừng giữa chừng
# (đã dính ngay lần thử đầu trên máy Mac thật: "$dich…").

# Biến toàn cục: hàm dọn dẹp chạy lúc bash thoát, khi đó biến local của chinh() không còn
tam=""; gan=""
don() {
  if [ -n "${gan}" ]; then hdiutil detach "${gan}" -quiet >/dev/null 2>&1 || true; fi
  if [ -n "${tam}" ]; then rm -rf "${tam}"; fi
  return 0
}
bao()  { printf '\n▶ %s\n' "$1"; }
dung() { printf '\n✘ %s\n\n' "$1" >&2; exit 1; }

# Bọc trong một hàm: tải dở chừng thì bash không chạy nửa file
chinh() {
  set -euo pipefail
  trap 'ma_thoat=$?; don; exit ${ma_thoat}' EXIT      # dọn xong vẫn trả đúng mã thoát ban đầu
  local APP="CineSchool.ORG.app"
  local NGUON="${CAI_MAC_NGUON:-https://github.com/vienglacial/cineschool-org/releases/latest/download}"

  [ "$(uname -s)" = "Darwin" ] || dung "Lệnh này chỉ dùng cho máy Mac."
  local macos; macos="$(sw_vers -productVersion)"
  [ "${macos%%.*}" -ge 11 ] || dung "App cần macOS 11 (Big Sur) trở lên, máy này đang là macOS ${macos}."

  # hw.optional.arm64 = 1 trên mọi máy chip Apple, kể cả khi Terminal đang chạy qua Rosetta (uname sẽ báo sai)
  local chip="x64" tenChip="Intel"
  if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ]; then chip="arm64"; tenChip="Apple"; fi

  tam="$(mktemp -d)"
  bao "Hỏi bản mới nhất…"
  curl -fsSL "${NGUON}/mac.json" -o "${tam}/mac.json" || dung "Chưa lấy được thông tin bản Mac. Kiểm tra mạng rồi chạy lại; nếu vừa có bản mới thì đợi ít phút."
  # mac.json do mình tạo: mỗi dòng một khoá, giá trị không chứa dấu ngoặc kép
  gia_tri() { sed -n "s/^ *\"${1}\": *\"\{0,1\}\([^\",]*\)\"\{0,1\},\{0,1\} *$/\1/p" "${tam}/mac.json" | head -1; }
  local ban tep ma
  ban="$(gia_tri version)"; tep="$(gia_tri "${chip}")"; ma="$(gia_tri "${chip}_sha256")"
  if [ -z "${ban}" ] || [ -z "${tep}" ] || [ "${#ma}" -ne 64 ]; then dung "Thông tin bản Mac không đọc được. Báo lại cho người gửi bạn lệnh này."; fi
  case "${tep}" in *[!A-Za-z0-9._-]*) dung "Tên file lạ trong thông tin bản Mac: ${tep}";; esac

  bao "Tải CineSchool.ORG ${ban} cho chip ${tenChip} (khoảng 100 MB)…"
  local lan=0
  until curl -fL -C - --connect-timeout 30 --progress-bar -o "${tam}/${tep}" "${NGUON}/${tep}"; do
    lan=$((lan + 1))
    [ "${lan}" -lt 20 ] || dung "Tải không xong sau nhiều lần thử. Kiểm tra mạng rồi chạy lại lệnh."
    echo "  mạng đứt, tải nối tiếp (lần $((lan + 1)))…"; sleep 3
  done
  [ "$(shasum -a 256 "${tam}/${tep}" | awk '{print $1}')" = "${ma}" ] || dung "File tải về không khớp bản gốc (có thể tải lỗi). Chạy lại lệnh."

  # /Applications nếu ghi được (tài khoản quản trị), không thì Applications riêng của người dùng
  local dich="/Applications"
  if [ ! -w "${dich}" ]; then dich="${HOME}/Applications"; mkdir -p "${dich}"; fi
  if pgrep -f "/${APP}/Contents/MacOS/" >/dev/null 2>&1; then dung "CineSchool.ORG đang mở. Tắt app (⌘Q) rồi chạy lại lệnh."; fi

  bao "Cài vào ${dich} …"
  gan="${tam}/o-dia"; mkdir -p "${gan}"
  hdiutil attach "${tam}/${tep}" -nobrowse -readonly -mountpoint "${gan}" -quiet || dung "Không mở được file cài."
  [ -d "${gan}/${APP}" ] || dung "File cài không có ${APP}."
  if [ -e "${dich}/${APP}" ]; then
    rm -rf "${dich}/${APP}" 2>/dev/null || dung "macOS không cho thay bản cũ. Kéo \"${APP}\" trong ${dich} vào Thùng rác rồi chạy lại lệnh (project và dữ liệu không mất)."
  fi
  ditto "${gan}/${APP}" "${dich}/${APP}"
  xattr -cr "${dich}/${APP}" 2>/dev/null || true
  codesign --verify --deep --strict "${dich}/${APP}" 2>/dev/null || dung "App vừa cài không nguyên vẹn. Chạy lại lệnh."

  printf '\n✔ Đã cài CineSchool.ORG %s vào %s\n  Từ giờ app tự cập nhật, không cần chạy lại lệnh này.\n\n' "${ban}" "${dich}"
  if [ "${CAI_MAC_KHONG_MO:-}" != "1" ]; then open "${dich}/${APP}"; fi
}
chinh "$@"
