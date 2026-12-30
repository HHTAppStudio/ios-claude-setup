---
description: Đưa SDK private vào source app (thêm mới, chuyển từ package) hoặc cập nhật SDK đang có lên bản mới, có ghi version
argument-hint: "<Kit> [version, để trống = tag mới nhất]"
---

Đưa SDK private vào app: $ARGUMENTS

Mẫu đã làm xong: https://github.com/HHTAppStudio/ios-speaker-cleaner — commit `5ed570f`, source ở `ios-speaker-cleaner/Core/SDK/`.

## Trước khi làm

- Xác định đang ở trường hợp nào: app chưa có SDK → **Thêm mới**; app đang dùng package (link GitHub, thư mục trên máy, hoặc `LocalPackages/` trong repo) → **Chuyển từ package**; đã có trong `docs/SDK-in-app.md` → **Cập nhật**.
- Clone SDK vào thư mục tạm, checkout đúng tag. Thêm mới: tag mới nhất. Chuyển từ package: **đúng version app đang dùng**, không nâng version cùng lúc.
- Chuyển từ package và cập nhật: working tree phải sạch, làm trên branch/worktree riêng (`/wt-new sdk-<kit>`).

## Thêm mới / chuyển từ package

1. Chép `Sources/<Module>` vào `<App>/Core/SDK/<Kit>/`; adapter vào thư mục con (`AdsKit/Google/`, `AnalyticsKit/Firebase/`, `ExperimentKit/Firebase/`). Chỉ chép module app đang dùng. Giữ file LICENSE của SDK ở `docs/` nếu có, không đưa vào bundle.
2. SDK public mà nó cần (GoogleMobileAds, UMP, Firebase, Alamofire…) vẫn là SPM: link thẳng vào app target, version theo `Package.swift` của SDK ở đúng tag đó. Chuyển từ package: gỡ package SDK private, giữ nguyên version SDK public đã resolve trong `Package.resolved`.
3. Không có `import <Kit>` trong app và test (cùng module); chuyển từ package thì bỏ các dòng đó. Tên type trùng với app → báo người dùng trước khi đổi tên.
4. Giữ hành vi như package gốc: app bật `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` thì type vốn không gắn actor phải thêm `nonisolated`; thêm `import Combine` ở file dùng `@Published` nếu thiếu; app compile Swift 6 thì xem cách speaker-cleaner xử lý callback của Google.
5. Resource: `Bundle.module` không còn, đổi sang bundle của app; string catalog để table riêng (vd. `AdsKit.xcstrings`).
6. Chép test của SDK vào `<App>Tests/SDK/` nếu chạy được trong app.
7. Ghi `docs/SDK-in-app.md` (mẫu dưới) và sửa mục SDK trong `.claude/rules/integrations.md`: SDK nào đang có trong app, không add package.

### SDK có shader hoặc thư viện nhị phân (vd. MetalSDKCore)

Vẫn chép vào `<App>/Core/SDK/<Kit>/` như trên, thêm các việc sau:

- Shader: đưa `.metallib` đã build sẵn vào app làm resource. File `.metal` và script build giữ trong repo nhưng để ngoài app target, nếu không Xcode sẽ compile thêm một bản.
- Chỗ nạp shader: đổi `Bundle.module` sang bundle của app và cho nạp `.metallib` của SDK **trước** `makeDefaultLibrary()`. App có file `.metal` riêng thì `makeDefaultLibrary()` trả về thư viện của app, không có hàm của SDK.
- Resource Xcode chép phẳng vào gốc bundle: kiểm tra code tìm file theo `subdirectory` vẫn thấy file, và tên không trùng resource của app.
- `binaryTarget` (`.xcframework`): đặt trong repo, link vào app target; embed nếu là dynamic framework.
- Sửa `.metal` trong app thì chạy lại script build của SDK rồi commit cả `.metallib`.
- Kiểm tra thêm: chạy app trên simulator **và** máy thật, vì hai nơi dùng hai file `.metallib` khác nhau.

## Cập nhật

Bản mới phải có tag ở repo SDK trước. Chưa có (thay đổi mới nằm trong app) → đề nghị đưa lên repo SDK và gắn tag, không tự push.

1. Lấy commit đang dùng trong `docs/SDK-in-app.md`, xem `git diff <commit cũ>..<tag mới> -- Sources/ Package.swift` trong repo SDK.
2. Áp đúng phần thay đổi đó vào `Core/SDK/`, giữ các chỗ đã chỉnh cho app. KHÔNG chép đè cả thư mục. `Package.swift` đổi version SDK public → báo người dùng.
3. Sửa version, commit và ngày trong `docs/SDK-in-app.md`.

## Kiểm tra

- `/build`, `/test`, rồi `/run` mở các màn dùng SDK: quảng cáo, paywall, consent, analytics.
- `grep` không còn `import <Kit>` hay khai báo package của SDK đó.
- `/sdk-check` đọc đúng version vừa ghi.
- Báo rõ phần chưa kiểm chứng (mua hàng thật, quảng cáo thật). Không tự archive hay submit.

## Mẫu `docs/SDK-in-app.md`

Đặt ngoài thư mục source để không bị đóng gói vào app. `/sdk-check` đọc cột 1 và 2 nên giữ nguyên thứ tự cột, mỗi SDK một dòng.

```markdown
# SDK trong app

| SDK | Version | Commit | Module đã chép | Ngày |
|---|---|---|---|---|
| AdsKit | 1.6.1 | 0b35ed9 | `AdsKit`, `AdsKitGoogle` | 2026-12-30 |
| AnalyticsKit | 1.2.1 | 0f0cfb2 | `AnalyticsKit`, `AnalyticsKitFirebase`, `ExperimentKit`, `ExperimentKitFirebase` | 2026-12-30 |

## Khác bản gốc

- <!-- SDK: file, chỉnh gì, vì sao (để compile / sửa hành vi được cho phép); lần cập nhật sau phải giữ lại -->
```
