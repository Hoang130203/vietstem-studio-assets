# VietSTEM Studio Assets

Kho tài nguyên và runtime **công khai** phục vụ cài đặt lần đầu (**First-Run Setup**) cho ứng dụng **VietSTEM Studio** (Windows-First · Agent-Driven STEM Video Studio).

> Mã nguồn ứng dụng chính nằm ở kho riêng tư; kho này **chỉ** chứa `manifest.json`, bộ Skill cho Coding Agent, script hỗ trợ, thông tin bản quyền, và các bản **GitHub Releases** sạch bản quyền thương mại (LGPL / MIT / Apache-2.0 / OFL).

## Thành phần Release `v1.0.0`

| ID | Tệp | Giấy phép | Mô tả |
| :--- | :--- | :--- | :--- |
| `ffmpeg` | `ffmpeg-win64-lgpl.zip` | **LGPL-2.1** | FFmpeg 8.1 shared Win64 (`ffmpeg.exe`, `ffprobe.exe`, DLL), dùng encoder phần cứng/OS (`h264_nvenc`, `h264_qsv`, `h264_amf`, `h264_mf`). Không kèm `libx264` GPL. |
| `vieneu-tts-cpp-win64` | `vieneu-tts-win-cpu.zip` | **MIT** | Runtime native C++ CPU của [VieNeu-TTS.cpp](https://github.com/dduongtrandai/VieNeu-TTS.cpp) v0.1.3. |
| `samples-vn` | `samples-vn-v1.zip` | **CC-BY / Nội bộ VietSTEM** | Bài giảng mẫu Toán 10 (**Thầy Minh**) kèm WAV 48kHz thật và dữ liệu `lipsync30fps`. |
| `agent-skills` | `agent-skills-v1.zip` | **MIT** | `SKILL.md` cho Antigravity / Claude Code / Codex / Cursor, sidecar `vieneu_sidecar.py`, script tải model và các tệp bản quyền. |

## Manifest URL

```text
https://raw.githubusercontent.com/Hoang130203/vietstem-studio-assets/main/manifest.json
```

## Tải model giọng đọc VieNeu-TTS v3

Sau khi cài `vieneu-tts-cpp-win64`, chạy script đi kèm (hoặc bấm tải từ ứng dụng):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\download-models.ps1
```

## Cài đặt Offline (USB cho trường học)

Với máy tính không có mạng hoặc mạng yếu, tải các file `.zip` từ mục [Releases](https://github.com/Hoang130203/vietstem-studio-assets/releases) chép vào USB, sau đó mở **VietSTEM Studio → Cài đặt (⚙) → Nạp gói Offline (.zip)**.

## Tái tạo các gói Release

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-release-assets.ps1
```

## Giấy phép

Xem thư mục [`LICENSES/`](./LICENSES/) để đọc đầy đủ điều khoản bản quyền từng thành phần bên thứ ba (`FFmpeg LGPL-2.1`, `VieNeu-TTS Apache-2.0`, `VieNeu-TTS.cpp MIT`, `Be Vietnam Pro / Lora OFL`).
