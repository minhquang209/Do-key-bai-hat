# Dò key bài hát · Song key finder

Tác giả / Author: **MQN** · Rev02 (24/12/2026)

Dò key (tông) của bài hát hoặc beat, tính tăng giảm cung để chuyển key, nghe và tải bản đã đổi tông (giữ nguyên tốc độ), và chọn tông nhạc theo kèn harmonica (tremolo, diatonic, chromatic). Giao diện Tiếng Việt / English.

**Dùng ngay:** https://minhquang209.github.io/Do-key-bai-hat/ — mở bằng Chrome/Edge, bấm biểu tượng *Cài đặt ứng dụng* trên thanh địa chỉ (Android: *Thêm vào màn hình chính*).

## Tính năng
- Dò key từ file nhạc/video (MP3, WAV, M4A, MP4, MOV, WebM) hoặc nghe trực tiếp âm thanh máy / micro
- Tăng giảm cung, nửa cung; nghe và tải MP3 / video đã đổi tông
- Chọn tông nhạc theo kèn harmonica
- Chạy hoàn toàn trên máy, không gửi âm thanh đi đâu; dùng được offline

## Cấu trúc
- `index.html`, `sw.js`, `manifest.webmanifest`, icon: web app (PWA), phục vụ qua GitHub Pages
- `electron/`: vỏ ứng dụng Windows (.exe)
- `tools/`: script đóng gói và trình cài `CaiDat.bat`
