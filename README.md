# CineSchool.ORG Studio

Bản cài đặt dành cho học viên CineSchool.ORG, có cho **Windows** và **Mac**.

## Cài trên Windows

Vào mục **[Releases](../../releases/latest)**, tải file `CineSchool-Setup-x.y.z.exe` (`x.y.z` là số phiên bản), mở file rồi làm theo các bước. App cài cho người dùng hiện tại, không cần quyền admin. Cần Windows 10 / 11 (64-bit).

Cài xong app **tự cập nhật** mỗi khi có bản mới, không cần tải lại.

## Cài trên Mac

Cần macOS 11 (Big Sur) trở lên.

Mở ứng dụng **Terminal** (bấm `⌘ + Space`, gõ `Terminal`, bấm Enter), dán dòng dưới đây vào rồi bấm Enter:

```
curl -fsSL https://raw.githubusercontent.com/vienglacial/cineschool-org/main/cai-mac.sh | bash
```

Lệnh tự chọn đúng bản cho máy của bạn (chip Apple hay Intel), tải về, cài vào Applications rồi mở app. Đợi tới khi hiện dòng `✔ Đã cài CineSchool.ORG` là xong.

- Lần đầu lưu file, Mac hỏi quyền vào thư mục Documents: chọn **Allow** (Cho phép).
- Từ đó app **tự cập nhật** như bản Windows, không cần chạy lại lệnh.

**Vì sao phải dùng dòng lệnh:** app chưa có chữ ký của Apple. File tải bằng trình duyệt sẽ bị Mac chặn ở lần mở đầu và báo "app bị hỏng". File tải bằng lệnh trên thì không bị chặn.

### Khác với Windows một chút

- Phím `Ctrl` trong hướng dẫn tương ứng phím `⌘ Command` trên Mac.
- Trên canvas video: vuốt hai ngón để kéo, chụm hai ngón (hoặc giữ `⌘` rồi lăn chuột) để phóng to, thu nhỏ.

### Cách khác: tự tải file .dmg

Chỉ dùng khi không chạy được dòng lệnh ở trên.

1. Vào **[Releases](../../releases/latest)**, tải file cho máy của bạn: `CineSchool-x.y.z-mac-arm64.dmg` cho chip Apple (M1, M2, M3, M4…), `CineSchool-x.y.z-mac-x64.dmg` cho chip Intel. Chưa biết máy dùng chip gì: bấm biểu tượng quả táo ở góc trên bên trái → **About This Mac**, xem dòng **Chip** hoặc **Processor**.
2. Mở file `.dmg`, kéo biểu tượng **CineSchool.ORG** sang thư mục **Applications**.
3. Lần đầu mở, Mac sẽ chặn và báo app "bị hỏng" (is damaged) hoặc "không thể xác minh". App không hỏng: bấm **Cancel** (Huỷ), đừng bấm Move to Trash. Mở **Terminal**, dán dòng dưới đây rồi bấm Enter, sau đó mở app lại:

   ```
   xattr -cr /Applications/CineSchool.ORG.app
   ```

## Ghi chú

Repo này **chỉ chứa file cài đặt** và dòng lệnh cài cho Mac (`cai-mac.sh`), không chứa mã nguồn của app.
