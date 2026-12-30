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

| SDK | Dùng cho | Repo | Modules | Cách đưa vào app |
|---|---|---|---|---|
| AdsKit | hiển thị ad, consent (UMP) + ATT | `git@github.com:HHTAppStudio/AdsKit.git` | `AdsKit`, `AdsKitGoogle` | chép source |
| AnalyticsKit | analytics, crashlytics, remote config, A/B test | `git@github.com:HHTAppStudio/AnalyticsKit.git` | analytics + crashlytics: `AnalyticsKit`, `AnalyticsKitFirebase`; remote config + A/B test: `ExperimentKit`, `ExperimentKitFirebase` | chép source |
| NetworkSDK | gọi API, xử lý mạng | `git@github.com:HHTAppStudio/NetworkSDK.git` | `NetworkSDK` | chép source |
| PurchaseKit | subscription / in-app purchase | `git@github.com:HHTAppStudio/PurchaseKit.git` | `PurchaseKit` | chép source |
| Kingfisher | tải + cache ảnh online | `https://github.com/onevcat/Kingfisher.git` | `Kingfisher` | SPM, upToNextMajorVersion |

- Chỉ thêm đúng SDK mà feature đang làm cần — không add cả bộ "cho sẵn". 5 SDK này đã được duyệt sẵn, không cần hỏi trước khi thêm.
- KHÔNG tự viết lại hoặc thêm lib khác cho các việc trên: không wrapper `URLSession`/Alamofire riêng, không gọi StoreKit/Firebase/Google Mobile Ads trực tiếp, không `AsyncImage` cho ảnh online. SDK thiếu tính năng hoặc có lỗi → dừng và báo để sửa ở repo SDK, không tự vá ở app.
- Version: khi task cần tới SDK (vd. user yêu cầu gắn quảng cáo → AdsKit), fetch tag mới nhất của repo ngay lúc đó rồi chép đúng tag ấy — `git ls-remote --tags --refs <repo> | awk -F/ '{print $NF}' | grep -E '^v?[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1` (bỏ tag beta/rc). Tag có tiền tố `v` → ghi version không có `v` (tag `v1.4.1` → `version = 1.4.1`). Không dùng version nhớ sẵn hay copy từ dự án khác. Dự án đã có SDK thì giữ version đang dùng; nâng version phải được đồng ý.
- `AnalyticsKitFirebase`, `ExperimentKitFirebase` cần `GoogleService-Info.plist` — hook `protect-secrets` chặn Claude tạo/sửa file này → nhờ user tự thêm.
- 4 kit private cần SSH key có quyền vào org `HHTAppStudio`; clone fail vì auth → báo user, không đổi sang HTTPS hay fork.
- Mẫu tham khảo (private, cần quyền vào org `HHTAppStudio`; chưa có trên máy thì `git clone --depth 1` vào thư mục tạm, chỉ đọc):
  - Cách chép SDK vào app: https://github.com/HHTAppStudio/ios-speaker-cleaner — `ios-speaker-cleaner/Core/SDK/`.
  - Cách setup và gọi từng SDK: https://github.com/HHTAppStudio/ios-marine-traffic — `ios-marine-traffic/Services/`: `AdsService.swift`, `AnalyticsService.swift` + `AnalyticsEvent+App.swift`, `FeatureFlags.swift` (ExperimentKit), `MarineAPI.swift` (NetworkSDK), `SubscriptionStore.swift` (PurchaseKit). Dự án này còn dùng SDK qua package: bỏ các dòng `import` SDK, không làm theo cách khai báo package.

## SDK private nằm trong app ngay từ đầu

Áp dụng cho mọi SDK private, cả debug lẫn release: 4 kit chung (AdsKit, AnalyticsKit, NetworkSDK, PurchaseKit) và SDK riêng của dự án, kể cả SDK có shader như MetalSDKCore. SDK public (Kingfisher, Firebase, Google Mobile Ads…) luôn là SPM.

- **Thêm SDK:** feature cần SDK nào thì chép source của SDK đó vào `<App>/Core/SDK/<Kit>/` ngay lúc đó bằng `/sdk-vendor <Kit>`. KHÔNG add package qua link GitHub hay thư mục trên máy, kể cả tạm để debug.
- **Quản lý version:** mỗi SDK một dòng trong `docs/SDK-in-app.md` (version, commit, module, ngày). Chép hoặc cập nhật SDK mà không sửa file này là chưa xong.
- **Cập nhật:** repo SDK là bản gốc dùng chung cho mọi dự án. Sửa lỗi hay thêm tính năng làm ở repo SDK và gắn tag trước, rồi từng app cập nhật bằng `/sdk-vendor <Kit>`. `/sdk-check` cho biết SDK nào có bản mới.
- **Sửa trong app:** chỉ sửa trong `Core/SDK/` những gì cần để compile. Sửa hành vi phải được người dùng cho phép, và ghi vào mục "Khác bản gốc" của `docs/SDK-in-app.md` để lần cập nhật sau không ghi đè mất.
- **Dự án cũ còn dùng package** (qua link, hoặc chép trong repo như `LocalPackages/`): không tự chuyển đổi; báo người dùng, được đồng ý mới chạy `/sdk-vendor`.

## SDK / service riêng của dự án

| SDK / Service | Dùng để | Lưu ý |
|---|---|---|
| <!-- backend API --> | <!-- base URL, auth --> | <!-- env nào, token ở đâu --> |

## Rules

- Ngoài các SDK chung ở trên: không thêm dependency mới khi chưa được đồng ý.
- Key/secret không hardcode, không commit.
