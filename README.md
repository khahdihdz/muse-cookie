# Muse Cookie Manager for Termux

[Tiếng Việt](#tiếng-việt) · [English](#english)

## Tiếng Việt

Công cụ Bash chạy trên **Termux (Android, không cần root)** để quản lý cookie phiên đăng nhập Muse.ai do chính người dùng cung cấp.

### Tính năng

- Thêm hoặc cập nhật nhiều hồ sơ cookie từ Cookie Header hoặc tự động chuyển JSON Cookie Export thành Cookie Header.
- Liệt kê các hồ sơ đã lưu (chỉ hiển thị tên).
- Gửi yêu cầu đến endpoint kiểm tra phiên và hiển thị HTTP status cùng phản hồi API.
- Sao chép cookie vào clipboard khi đã cài Termux:API.
- Xóa hồ sơ cookie cục bộ.
- Cài lệnh ngắn `muse` để mở công cụ từ bất kỳ thư mục nào.
- Tự kiểm tra và cập nhật phiên bản mới mỗi lần khởi chạy; có thể kiểm tra thủ công trong menu.
- Tự thử tải lại khi mạng chập chờn; kiểm tra cú pháp Bash của bản tải về trước khi thay thế.
- Bản cập nhật lỗi hoặc không hợp lệ không ghi đè script đang dùng; chế độ tự cập nhật chạy im lặng khi không có thay đổi.
- Khi cập nhật, thay thế bản script đang chạy và dọn tệp tải tạm.
- Gỡ cài đặt toàn bộ script và lệnh ngắn từ menu; cookie đã lưu được giữ lại.

### Cài đặt nhanh

Mở Termux và chạy:

```bash
mkdir -p ~/bin && curl -fsSL https://raw.githubusercontent.com/khahdihdz/muse-cookie/main/muse-cookie.sh -o ~/bin/muse-cookie && chmod 700 ~/bin/muse-cookie && ~/bin/muse-cookie
```

Yêu cầu: `bash`, `curl`. Nếu muốn dùng chức năng clipboard, cài ứng dụng Termux:API tương thích và chạy:

```bash
pkg install termux-api
```

### Tự động cập nhật

Mỗi lần chạy `~/bin/muse-cookie` hoặc `muse`, công cụ sẽ kiểm tra bản trên GitHub. Nếu có thay đổi, script hợp lệ sẽ thay thế bản đang chạy rồi tự khởi động lại. Nếu mất mạng hoặc GitHub không truy cập được, bản hiện tại vẫn tiếp tục chạy.

Chọn **8. Kiểm tra cập nhật phiên bản** để kiểm tra thủ công. Tệp tải tạm sẽ được dọn sau khi kiểm tra hoặc cập nhật. Cookie đã lưu không bị ảnh hưởng.

### Lệnh ngắn và gỡ cài đặt

Chọn **6. Cài lệnh ngắn (muse)** để tạo symlink `~/bin/muse` và thêm `~/bin` vào PATH.

Chọn **7. Gỡ toàn bộ script và lệnh ngắn** để xóa script đang cài, xóa symlink `muse` nếu nó trỏ đến script này và gỡ dòng PATH do công cụ thêm. Bạn phải nhập chính xác `XOA` để xác nhận. Cookie đã lưu trong `~/.config/muse-cookie/` được giữ nguyên; thao tác này không xóa dữ liệu tài khoản.

### Cách sử dụng

1. Chạy `~/bin/muse-cookie` hoặc `muse` nếu đã cài lệnh ngắn.
2. Chọn **1** để thêm tài khoản.
3. Nhập tên hồ sơ, chọn định dạng Cookie Header hoặc JSON Cookie Export, sau đó dán dữ liệu. Khi nhập JSON nhiều dòng, nội dung được ẩn và mỗi dấu `•` xác nhận một dòng đã nhận; nhập `END` trên một dòng riêng để hoàn tất. Nếu kết thúc nhập trước `END`, công cụ sẽ báo lỗi thay vì xử lý dữ liệu thiếu. Định dạng JSON yêu cầu `jq` (`pkg install jq`).
4. Dùng các mục **2–8** để quản lý tài khoản, cập nhật hoặc gỡ cài đặt.

Cookie phải chứa khóa phiên `hatch_sess`. Bạn cần tự lấy cookie từ phiên đăng nhập của mình trên trình duyệt; công cụ không tự đăng nhập hoặc trích xuất cookie từ trình duyệt.

### Lưu trữ và bảo mật

- Cookie được lưu cục bộ tại `~/.config/muse-cookie/accounts/`.
- Thư mục có quyền `700`, tệp cookie có quyền `600`.
- Cookie không được ghi vào repository hoặc gửi đến máy chủ của dự án.
- Khi kiểm tra, cookie được gửi trực tiếp đến `https://muse.ai/api/auth/check` qua HTTPS. Chỉ sử dụng với tài khoản bạn sở hữu hoặc được ủy quyền.
- Không chia sẻ cookie hoặc đăng cookie trong issue/log công khai. Thu hồi phiên nếu cookie bị lộ.

**Lưu ý:** HTTP 200 không mặc nhiên chứng minh phiên còn hợp lệ; hãy đọc phản hồi API. Muse.ai có thể thay đổi endpoint hoặc định dạng phản hồi.

### Gỡ cài đặt thủ công

Xóa script:

```bash
rm -f ~/bin/muse-cookie
```

Xóa cả cookie đã lưu (không thể hoàn tác):

```bash
rm -rf ~/.config/muse-cookie
```

### Miễn trừ

Dự án độc lập, không liên kết hoặc được Muse.ai bảo trợ. Người dùng chịu trách nhiệm tuân thủ điều khoản dịch vụ và pháp luật hiện hành. Phần mềm được cung cấp “nguyên trạng”.

## English

A Bash utility for **Termux on Android (no root required)** that manages Muse.ai session cookies supplied by the user.

### Features

- Add or update cookie profiles from a Cookie Header or automatically convert a JSON Cookie Export into a Cookie Header.
- Send a session-check request and display the HTTP status and API response.
- Copy cookies to the Android clipboard with Termux:API.
- Delete a locally stored cookie profile.
- Install the `muse` shortcut.
- Automatically check for and apply updates at launch, with a manual update option.
- Retry transient downloads and validate Bash syntax before replacing the active script.
- Keep the current script if an update is invalid; silent startup checks do not print unnecessary update messages.
- Replace the active script and clean temporary update files.
- Uninstall the script and shortcut from the menu while preserving saved cookies.

### Quick install

```bash
mkdir -p ~/bin && curl -fsSL https://raw.githubusercontent.com/khahdihdz/muse-cookie/main/muse-cookie.sh -o ~/bin/muse-cookie && chmod 700 ~/bin/muse-cookie && ~/bin/muse-cookie
```

Requirements: `bash` and `curl`. Clipboard support additionally requires Termux:API.

### Automatic updates

At each launch, the tool checks GitHub. A valid changed script replaces the active copy and restarts. If offline, the current version continues running. Select **8. Check for updates** for a manual check. Saved cookies are unaffected.

### Shortcut and uninstall

Select **6. Install short command (muse)** to create the `~/bin/muse` symlink and configure PATH.

Select **7. Uninstall script and shortcut** to delete the active script, remove the `muse` symlink if it points to this script, and remove the PATH line added by the tool. Type `XOA` to confirm. Saved cookies in `~/.config/muse-cookie/` are preserved.

### Usage

Run `~/bin/muse-cookie` or `muse`, then use the menu. Choose either a Cookie Header or a JSON Cookie Export. While multiline JSON is being pasted, its contents stay hidden and each `•` confirms that one line was received. Enter `END` on a separate line to finish; if input ends before `END`, the tool reports an error instead of processing incomplete data. JSON conversion requires `jq` (`pkg install jq`). The resulting cookie must contain `hatch_sess`. Obtain it from your own authenticated browser session; the tool does not log in or extract browser cookies.

### Storage and security

Cookies are stored locally in `~/.config/muse-cookie/accounts/` with restrictive permissions. They are not committed to this repository. The session-check function sends the cookie directly to Muse.ai over HTTPS. Treat cookies as credentials and never publish them.

HTTP 200 alone does not prove a session is valid; inspect the API response.

### Manual uninstall

Remove the script:

```bash
rm -f ~/bin/muse-cookie ~/bin/muse
```

To also remove saved cookies (irreversible):

```bash
rm -rf ~/.config/muse-cookie
```

### Disclaimer

This independent project is not affiliated with or endorsed by Muse.ai. Use it only with accounts you own or are authorized to access.
