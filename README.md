# Theme Auto-Reset (Bootloop Guard)

Module Magisk/KernelSU tự động **reset theme MIUI/HyperOS về mặc định** khi máy bị bootloop do theme.

## Vấn đề

Cài theme lỗi (hoặc theme không tương thích) có thể làm máy bootloop. Cách chữa thủ công là vào recovery xoá `/data/system/theme` và data Theme Manager. Module này tự làm việc đó sau vài lần boot thất bại.

## Cách hoạt động

1. `post-fs-data.sh` chạy mỗi lần boot (trước khi system server khởi động) và tăng bộ đếm trong `/data/adb/theme_autoreset.count`.
2. Nếu bộ đếm đạt ngưỡng (**mặc định 3**), module xoá:
   - `/data/system/theme/*`
   - `/data/system/theme_magic/*`
   - data của `com.android.thememanager` (nếu đã truy cập được)
   - rồi đưa bộ đếm về 0.
3. `service.sh` chờ `sys.boot_completed=1`; boot thành công thì reset bộ đếm về 0.

Boot bình thường → bộ đếm luôn về 0, module không làm gì cả.

## Cài đặt

- **Magisk/KernelSU app**: Modules → Install from storage → chọn `theme_autoreset-v1.0.zip`
- **TWRP/OrangeFox**: Install → chọn cùng file zip → reboot system

## Cấu hình

Sửa đầu file `post-fs-data.sh` trong module (hoặc source trước khi build zip):

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `THRESHOLD` | `3` | Số lần boot thất bại liên tiếp trước khi reset theme |
| `BACKUP` | `0` | `1` = giữ bản backup theme vào `/data/media/0/theme_autoreset_backup` trước khi xoá |

## Log & trạng thái

- Bộ đếm: `/data/adb/theme_autoreset.count`
- Log: `/data/adb/theme_autoreset.log`

Xem log:

```sh
su -c cat /data/adb/theme_autoreset.log
```

## Cấu trúc file

```
module.prop            # metadata module
post-fs-data.sh        # đếm boot + reset theme
service.sh             # reset bộ đếm khi boot thành công
uninstall.sh           # dọn file khi gỡ module
META-INF/...           # installer cho TWRP
theme_autoreset-v1.0.zip  # bản đóng gói flash được
```

## Lưu ý

- Không thay thế cho việc backup dữ liệu trước khi nghịch theme.
- Chỉ can thiệp vào theme, không đụng module Magisk khác.
- Nếu bootloop vẫn tiếp diễn sau khi module đã reset theme, nguyên nhân có thể là module Magisk khác hoặc ROM.
