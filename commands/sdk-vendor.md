---
description: Gộp SDK private vào source app trước khi release, hoặc cập nhật SDK đã gộp lên bản mới
argument-hint: "[Kit, để trống = mọi SDK private app đang dùng]"
---

Gộp SDK private vào app: $ARGUMENTS

Mẫu đã làm xong: https://github.com/HHTAppStudio/ios-speaker-cleaner — commit `5ed570f`, source ở `ios-speaker-cleaner/Core/SDK/`.

## Trước khi làm

- Working tree phải sạch; làm trên branch/worktree riêng (`/wt-new sdk-vendor`).
- Clone SDK vào thư mục tạm, checkout đúng tag. Gộp lần đầu: dùng **đúng version app đang pin**, không nâng version cùng lúc.

## Gộp lần đầu

1. Chép `Sources/<Module>` vào `<App>/Core/SDK/<Kit>/`; adapter vào thư mục con (`AdsKit/Google/`, `AnalyticsKit/Firebase/`, `ExperimentKit/Firebase/`). Chỉ chép module app đang dùng. Giữ file LICENSE của SDK ở `docs/` nếu có, không đưa vào bundle.
2. Gỡ package SDK private khỏi project. SDK public mà nó kéo theo (GoogleMobileAds, UMP, Firebase, Alamofire…) vẫn là SPM: link thẳng vào app target, giữ nguyên version đã resolve trong `Package.resolved`.
3. Bỏ `import <Kit>` ở toàn app và test (nay cùng module). Tên type trùng với app → báo người dùng trước khi đổi tên.
4. Giữ hành vi như package gốc: app bật `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` thì type vốn không gắn actor phải thêm `nonisolated`; thêm `import Combine` ở file dùng `@Published` nếu thiếu; app compile Swift 6 thì xem cách speaker-cleaner xử lý callback của Google.
5. Resource: `Bundle.module` không còn, đổi sang bundle của app; string catalog để table riêng (vd. `AdsKit.xcstrings`).
6. Chép test của SDK vào `<App>Tests/SDK/` nếu chạy được trong app.
7. Ghi `docs/SDK-in-app.md` (mẫu dưới) và sửa mục SDK trong `.claude/rules/integrations.md`: SDK nào đã gộp, không add lại package.

## Cập nhật SDK đã gộp

1. Lấy commit đang dùng trong `docs/SDK-in-app.md`, xem `git diff <commit cũ>..<tag mới> -- Sources/ Package.swift` trong repo SDK.
2. Áp đúng phần thay đổi đó vào `Core/SDK/`, giữ các chỗ đã chỉnh cho app. KHÔNG chép đè cả thư mục. `Package.swift` đổi version SDK public → báo người dùng.
3. Sửa version, commit và ngày trong `docs/SDK-in-app.md`.

## Kiểm tra

- `/build`, `/test`, rồi `/run` mở các màn dùng SDK: quảng cáo, paywall, consent, analytics.
- `grep` không còn `import <Kit>` hay URL package của SDK đã gộp.
- `/sdk-check` đọc đúng version vừa ghi.
- Báo rõ phần chưa kiểm chứng (mua hàng thật, quảng cáo thật). Bản đã gộp là bản phải test trước khi gửi App Store. Không tự archive hay submit.

## Mẫu `docs/SDK-in-app.md`

Đặt ngoài thư mục source để không bị đóng gói vào app. `/sdk-check` đọc cột 1 và 2 nên giữ nguyên thứ tự cột, mỗi SDK một dòng.

```markdown
# SDK trong app

| SDK | Version | Commit | Module đã chép | Ngày |
|---|---|---|---|---|
| AdsKit | 1.6.1 | 0b35ed9 | `AdsKit`, `AdsKitGoogle` | 2026-12-30 |
| AnalyticsKit | 1.2.1 | 0f0cfb2 | `AnalyticsKit`, `AnalyticsKitFirebase`, `ExperimentKit`, `ExperimentKitFirebase` | 2026-12-30 |

## Khác bản gốc

- <!-- từng chỗ đã chỉnh cho app này, lần cập nhật sau phải giữ lại -->
```
