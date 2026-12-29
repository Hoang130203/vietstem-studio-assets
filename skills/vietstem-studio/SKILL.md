---
name: vietstem-studio
description: >-
  Tạo, biên tập, kiểm tra hình ảnh (Visual QA) và xuất video bài giảng Toán, Lý, Hóa THPT qua VietSTEM Studio MCP (vietstem-mcp.exe) theo quy trình Audio-First, 8 Core Components + CustomStage và đạo diễn giáo viên.
---

# Skill: Tạo Video Giảng dạy Toán – Lý – Hóa với VietSTEM Studio MCP

Khi người dùng yêu cầu tạo video bài giảng Toán, Lý, Hóa THPT bằng **VietSTEM Studio**:

## 1. Kết nối MCP (Windows)
Dùng cầu nối console `vietstem-mcp.exe` (tự khởi chạy GUI `vietstem-studio.exe` nếu chưa mở):
```json
{
  "mcpServers": {
    "vietstem-studio": {
      "command": "D:\\ProjectWithQL1\\stemtool\\vietstem-studio\\build\\bin\\vietstem-mcp.exe"
    }
  }
}
```

## 2. Quy trình bắt buộc
1. **Đọc hợp đồng trước:** Gọi `get_authoring_guide` ở đầu phiên để nắm tọa độ Safe Zones (`1920×1080`), 8 Core Components + `CustomStage` SDK, và quy tắc TTS.
2. **Kiểm chứng kiến thức trước khi dựng:** Giải kỹ bài toán, kiểm tra đại số, đơn vị Vật lý, cân bằng phương trình Hóa học.
3. **Khởi tạo & hiển thị tiến độ:** Gọi `create_project` (hoặc `open_project`) rồi `set_lesson_plan` để người dùng theo dõi trực tiếp dàn ý trên thanh bên trái. Để trống `voiceId` khi gọi `create_project` để tự động dùng giọng mặc định trong app (mặc định Nam: `"Hải Đăng"`, Nữ: `"Trúc Ly"`).
4. **Audio-First cho từng cảnh:**
   - Chia mỗi `cue` thành 1 ý ngắn (2–6 giây, 15–35 từ tiếng Việt).
   - Luôn tách biệt `subtitleText` (chuẩn ký hiệu Toán/Lý/Hóa) và `spokenText` (phiên âm tiếng Việt tự nhiên, không chứa `\frac`, `->`, `>=`, `=`, `^`, `H2SO4`, `CO2`).
   - Gọi `synthesize_scene_audio` trước để nhận `startMs` và `durationMs` chính xác. Không truyền mảng `lipsync30fps` vào `upsert_scene` (app tự lưu riêng tại `scenes/<id>.audio.json`).
5. **Dựng bảng & đạo diễn giáo viên:**
   - Luôn đọc `get_project_state` trước khi chỉnh bài đang mở để nắm `stateRevision`, `appVoiceDefaults`, `activeJobs.voiceChange`, và `recentChanges` từ người dùng. Nếu công cụ ghi trả về `USER_VOICE_CHANGE_IN_PROGRESS`, chờ người dùng đổi giọng xong rồi mới ghi tiếp để tránh xung đột.
   - Ưu tiên 8 Core Components (`TitleBanner`, `MathFormula` với `\htmlId`, `ChemEquation`, `SignTable`, `Coordinate2D`, `StepList`, `CalloutBox`, `ImageCard`).
   - Dùng `CustomStage` (Canvas2D sandbox) cho hình không gian 3D (`project3D`), thí nghiệm Hóa (`drawBeaker`), dao động/sóng/mạch điện/quang học.
   - Ưu tiên `directions` cấp cao (`walkTo`, `pointFromCenter`, `intent`) — thước tự đổi tay giữa đường. Giáo viên tự động giữ nguyên vị trí (`startSide` kế thừa `endSide` cảnh trước) và nhịp thở/chớp mắt/tay xuyên suốt các cảnh.
   - Chuyển cảnh mặc định giữa các cảnh là `transitionIn: { type: "eraser_wipe", durationMs: 2200 }` (tấm lau bảng cỡ nhỏ xóa chéo 10 lượt từ phía giáo viên sang góc đối diện kèm tiếng lau bảng tự tổng hợp, sau đó phấn viết chậm dần từ trái sang phải, trên xuống dưới). Dùng `effect: "chalk_write"` và `stage.enterProgress` / `helpers.drawChalkLine` trong `CustomStage` để đồng bộ nét phấn vẽ sau khi lau.
   - Gọi `upsert_scene` hoặc `patch_scene` để hiển thị live ngay trên sân khấu.
6. **Bắt buộc tự kiểm tra hình ảnh (Visual QA):**
   - Sau mỗi lần `upsert_scene`, gọi `inspect_scene_frames` để kiểm tra ảnh lưới 2×2 và danh sách `issues`.
   - Sửa ngay mọi lỗi `ELEMENT_OVERLAP`, `OUT_OF_STAGE`, `TEXT_OVERFLOW`, hoặc `TEACHER_COVERS_BOARD` rồi kiểm tra lại.
7. **Xem trước & Xuất MP4:**
   - Gọi `control_preview(action="play")` cho người dùng duyệt.
   - Khi được đồng ý, gọi `export_video` (non-blocking, trả về `jobId`) và theo dõi qua `get_export_status`.

## 3. Mở rộng đa máy: Tạo nhân vật giáo viên & thêm giọng mẫu mới
- Không mặc định tên giọng nhân bản của máy khác luôn tồn tại. Luôn gọi `list_voices` và `list_teachers` để xem tài nguyên có sẵn trên máy hiện tại.
- **Thêm giọng nhân bản mới (`register_voice`):** Truyền `voiceId`, `wavPath` (tệp `.wav` sạch dài 1.5s–60s trên máy này), `label` và `gender` (`male` | `female` | `other`). Ứng dụng chuẩn hóa về 48kHz mono PCM16 vào `%LOCALAPPDATA%\VietSTEMStudio\tts\voices\` và tự nạp nóng vào sidecar VieNeu-TTS.
- **Tạo nhân vật giáo viên mới (`register_teacher`):** Hỗ trợ 2 chế độ và lưu bền vững tại `%LOCALAPPDATA%\VietSTEMStudio\teachers\<id>\`:
  1. **Biến thể màu từ mẫu có sẵn (nhanh, khuyên dùng):** truyền `basePreset` (`thay_minh_v1` | `co_lan_v1`) + `paletteJson` (`{shirtColor, pantsColor, hairColor, skinColor, accentColor}` theo mã `#RRGGBB`), tùy chọn `defaultVoice`, `avatarSvg`.
  2. **Rig SVG tùy chỉnh hoàn toàn:** truyền `rigSvg` (không chứa `<script>`, `<foreignObject>`, hay event handler) có đủ các khớp bắt buộc: `id="teacher"`, `id="pose"`, `id="head"`, `id="activeArm"`, `id="upper"`, `id="fore"`.
- Sau khi tạo xong, truyền `avatarPreset: "<id>"` vào `create_project` hoặc `update_project_settings`. Nhân vật tự hiển thị live trên sân khấu, bảng điều khiển phải và khi xuất MP4 headless.

## 4. Tự cập nhật ứng dụng (Auto-Update 1-click hoặc qua AI)
- Gọi `check_app_update(forceRefresh?)` để kiểm tra bản mới trên GitHub Releases (`Hoang130203/vietstem-studio-assets`).
- Khi phản hồi MCP có trường `appUpdate` (`updateAvailable`), lâu lâu nhắc nhẹ người dùng có thể bấm **Cập nhật 1-click** trong app hoặc bảo AI chạy `update_app(confirm=true)`. Không tự ý cập nhật khi chưa có sự đồng ý của người dùng.
