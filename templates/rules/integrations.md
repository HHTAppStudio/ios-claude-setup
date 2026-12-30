---
paths:
  - "**/Services/**"
  - "**/*.plist"
  - "**/Package.swift"
  - "**/Podfile"
  - "**/*.pbxproj"
---

# Integrations

<!-- Chỉnh `paths` ở trên theo nơi đặt code tích hợp của dự án. Bổ sung SDK/service riêng của dự án vào bảng thứ hai. -->

## SDK chung (ưu tiên dùng khi feature cần tới)

Không phải repo nào cũng cài sẵn. Khi một feature cần tới chức năng bên dưới, SDK tương ứng luôn là lựa chọn ưu tiên: repo chưa có thì thêm vào lúc đó, đã có thì dùng luôn.

| SDK | Dùng cho | Repo (SPM) | Products | Pin |
|---|---|---|---|---|
| AdsKit | hiển thị ad, consent (UMP) + ATT | `git@github.com:HHTAppStudio/AdsKit.git` | `AdsKit`, `AdsKitGoogle` | exactVersion |
| AnalyticsKit | analytics, crashlytics, remote config, A/B test | `git@github.com:HHTAppStudio/AnalyticsKit.git` | analytics + crashlytics: `AnalyticsKit`, `AnalyticsKitFirebase`; remote config + A/B test: `ExperimentKit`, `ExperimentKitFirebase` | exactVersion |
| NetworkSDK | gọi API, xử lý mạng | `git@github.com:HHTAppStudio/NetworkSDK.git` | `NetworkSDK` | exactVersion |
| PurchaseKit | subscription / in-app purchase | `git@github.com:HHTAppStudio/PurchaseKit.git` | `PurchaseKit` | exactVersion |
| Kingfisher | tải + cache ảnh online | `https://github.com/onevcat/Kingfisher.git` | `Kingfisher` | upToNextMajorVersion |

- Chỉ thêm đúng SDK mà feature đang làm cần — không add cả bộ "cho sẵn". 5 SDK này đã được duyệt sẵn, không cần hỏi trước khi thêm.
- KHÔNG tự viết lại hoặc thêm lib khác cho các việc trên: không wrapper `URLSession`/Alamofire riêng, không gọi StoreKit/Firebase/Google Mobile Ads trực tiếp, không `AsyncImage` cho ảnh online. SDK thiếu tính năng → dừng và báo, không tự vá ở app.
- Version: khi task cần tới SDK (vd. user yêu cầu gắn quảng cáo → AdsKit), fetch tag mới nhất của repo ngay lúc đó rồi pin theo tag ấy — `git ls-remote --tags --refs <repo> | awk -F/ '{print $NF}' | grep -E '^v?[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1` (bỏ tag beta/rc). Tag có tiền tố `v` → ghi version không có `v` (tag `v1.4.1` → `version = 1.4.1`). Không dùng version nhớ sẵn hay copy từ dự án khác. Dự án đã có SDK thì giữ version đang pin; nâng version phải được đồng ý.
- `AnalyticsKitFirebase`, `ExperimentKitFirebase` cần `GoogleService-Info.plist` — hook `protect-secrets` chặn Claude tạo/sửa file này → nhờ user tự thêm.
- 4 kit private cần SSH key có quyền vào org `HHTAppStudio`; resolve fail vì auth → báo user, không đổi sang HTTPS hay fork.
- Mẫu tích hợp qua link (debug): https://github.com/HHTAppStudio/ios-marine-traffic (private, cần quyền vào org `HHTAppStudio`). Chưa có trên máy thì `git clone --depth 1 git@github.com:HHTAppStudio/ios-marine-traffic.git` vào thư mục tạm, chỉ đọc. Xem:
  - Khai báo package, link product: `ios-marine-traffic.xcodeproj/project.pbxproj` (URL và version lấy theo mục này, không copy từ đó).
  - Setup từng SDK trong `ios-marine-traffic/Services/`: `AdsService.swift`, `AnalyticsService.swift` + `AnalyticsEvent+App.swift`, `FeatureFlags.swift` (ExperimentKit), `MarineAPI.swift` (NetworkSDK), `SubscriptionStore.swift` (PurchaseKit).

## SDK private: debug dùng link, release gộp vào app

Áp dụng cho 4 kit private (AdsKit, AnalyticsKit, NetworkSDK, PurchaseKit). SDK public (Kingfisher, Firebase, Google Mobile Ads…) luôn là SPM.

- **Đang phát triển / debug:** dùng package qua link GitHub như bảng trên, pin `exactVersion`.
- **Chuẩn bị release** (người dùng nói sắp archive, gửi TestFlight để duyệt, submit App Store): SDK private phải nằm trong source app ở `<App>/Core/SDK/`, không còn là package. Chưa gộp thì nhắc người dùng và chạy `/sdk-vendor` **trước** vòng test cuối, để bản đã test đúng là bản gửi đi. Gộp rồi thì giữ luôn, không đổi qua lại mỗi lần release.
- **Version:** SDK đã gộp phải ghi version + commit trong `docs/SDK-in-app.md`. Trước mỗi release chạy `/sdk-check` để biết SDK nào có bản mới trên GitHub; nâng version phải được đồng ý.
- **Sửa lỗi SDK:** sửa ở repo SDK và gắn tag trước, rồi cập nhật bản trong app bằng `/sdk-vendor <Kit>`. Chỉ sửa trực tiếp trong `Core/SDK/` những gì cần để compile trong app, và ghi vào "Khác bản gốc".
- Mẫu đã gộp: https://github.com/HHTAppStudio/ios-speaker-cleaner (`ios-speaker-cleaner/Core/SDK/`).

## SDK / service riêng của dự án

| SDK / Service | Dùng để | Lưu ý |
|---|---|---|
| <!-- backend API --> | <!-- base URL, auth --> | <!-- env nào, token ở đâu --> |

## Rules

- Ngoài các SDK chung ở trên: không thêm dependency mới khi chưa được đồng ý.
- Key/secret không hardcode, không commit.
