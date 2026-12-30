---
description: So version SDK private app đang dùng với bản mới nhất trên GitHub
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}"/scripts/sdk-check.sh:*)
---

Chạy `"${CLAUDE_PLUGIN_ROOT}"/scripts/sdk-check.sh` (exit 1 = có SDK cần xem, không phải lỗi script) và tóm tắt:

- `↑` có bản mới: đọc commit giữa hai tag trong repo SDK, nói ngắn gọn bản mới sửa gì, có đáng nâng không. KHÔNG tự nâng — hỏi người dùng. Được đồng ý: SDK qua SPM thì đổi `exactVersion`; SDK đã gộp thì chạy `/sdk-vendor <Kit>`.
- `?` trỏ tới thư mục trên máy: báo người dùng, đề nghị đổi sang package qua link GitHub, pin đúng version đang dùng.
- `?` đã gộp nhưng chưa ghi version: tìm trong git log, docs và `.claude/rules/integrations.md` của dự án xem chép từ tag nào, rồi ghi vào `docs/SDK-in-app.md` theo mẫu ở `/sdk-vendor`. Không chắc thì hỏi, không đoán.
