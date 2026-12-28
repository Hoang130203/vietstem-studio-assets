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
3. **Khởi tạo & hiển thị tiến độ:** Gọi `create_project` (hoặc `open_project`) rồi `set_lesson_plan` để người dùng theo dõi trực tiếp dàn ý trên thanh bên trái.
4. **Audio-First cho từng cảnh:**
   - Chia mỗi `cue` thành 1 ý ngắn (2–6 giây, 15–35 từ tiếng Việt).
   - Luôn tách biệt `subtitleText` (chuẩn ký hiệu Toán/Lý/Hóa) và `spokenText` (phiên âm tiếng Việt tự nhiên, không chứa `\frac`, `->`, `>=`, `=`, `^`, `H2SO4`, `CO2`).
   - Gọi `synthesize_scene_audio` trước để nhận `startMs` và `durationMs` chính xác. Không truyền mảng `lipsync30fps` vào `upsert_scene` (app tự lưu riêng tại `scenes/<id>.audio.json`).
5. **Dựng bảng & đạo diễn giáo viên:**
   - Ưu tiên 8 Core Components (`TitleBanner`, `MathFormula` với `\htmlId`, `ChemEquation`, `SignTable`, `Coordinate2D`, `StepList`, `CalloutBox`, `ImageCard`).
   - Dùng `CustomStage` (Canvas2D sandbox) cho hình không gian 3D (`project3D`), thí nghiệm Hóa (`drawBeaker`), dao động/sóng/mạch điện/quang học.
   - Ưu tiên `directions` cấp cao (`walkTo`, `pointFromCenter`, `intent`) — thước tự đổi tay giữa đường. Chỉ dùng `teacherActions` khi cần trỏ từng mốc `arriveAt` chi tiết.
   - Gọi `upsert_scene` hoặc `patch_scene` để hiển thị live ngay trên sân khấu.
6. **Bắt buộc tự kiểm tra hình ảnh (Visual QA):**
   - Sau mỗi lần `upsert_scene`, gọi `inspect_scene_frames` để kiểm tra ảnh lưới 2×2 và danh sách `issues`.
   - Sửa ngay mọi lỗi `ELEMENT_OVERLAP`, `OUT_OF_STAGE`, `TEXT_OVERFLOW`, hoặc `TEACHER_COVERS_BOARD` rồi kiểm tra lại.
7. **Xem trước & Xuất MP4:**
   - Gọi `control_preview(action="play")` cho người dùng duyệt.
   - Khi được đồng ý, gọi `export_video` (non-blocking, trả về `jobId`) và theo dõi qua `get_export_status`.
