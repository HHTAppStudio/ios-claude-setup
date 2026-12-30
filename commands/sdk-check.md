---
description: So version SDK private app đang dùng với bản mới nhất trên GitHub
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}"/scripts/sdk-check.sh:*)
---

Chạy `"${CLAUDE_PLUGIN_ROOT}"/scripts/sdk-check.sh` (exit 1 = có SDK cần xem, không phải lỗi script) và tóm tắt:

- `↑` có bản mới: đọc commit giữa hai tag trong repo SDK, nói ngắn gọn bản mới sửa gì, có đáng nâng không. KHÔNG tự nâng — hỏi người dùng. Được đồng ý: chạy `/sdk-vendor <Kit>`.
- `?` trỏ tới thư mục ngoài repo: báo người dùng, đề nghị đưa SDK vào app bằng `/sdk-vendor <Kit>`, đúng version đang dùng.
- `SPM`: dự án cũ còn dùng package qua link — báo người dùng, đề nghị `/sdk-vendor <Kit>`. Không tự chuyển.
- `package trong repo`: SDK chép vào repo nhưng còn ở dạng package (vd. `LocalPackages/`): build bình thường, báo người dùng và đề nghị chuyển vào source app bằng `/sdk-vendor <Kit>`. Không tự chuyển. `N commit sửa trong app` nghĩa là bản trong app có thể đã khác bản gốc: khi cập nhật phải giữ các thay đổi đó.
- `?` đã gộp nhưng chưa ghi version: tìm trong git log, docs và `.claude/rules/integrations.md` của dự án xem chép từ tag nào, rồi ghi vào `docs/SDK-in-app.md` theo mẫu ở `/sdk-vendor`. Không chắc thì hỏi, không đoán.
