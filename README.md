# Muse Cookie Manager for Termux

[Tiếng Việt](#tiếng-việt) · [English](#english)

## Tiếng Việt

Công cụ Bash chạy trên **Termux (Android, không cần root)** để quản lý cookie phiên đăng nhập Muse.ai do chính người dùng cung cấp.

### Tính năng

- Thêm hoặc cập nhật nhiều hồ sơ cookie.
- Liệt kê các hồ sơ đã lưu (chỉ hiển thị tên).
- Gửi yêu cầu đến endpoint kiểm tra phiên và hiển thị HTTP status cùng phản hồi API.
- Sao chép cookie vào clipboard khi đã cài Termux:API.
- Xóa hồ sơ cookie cục bộ.

### Cài đặt nhanh

Mở Termux và chạy:

```bash
mkdir -p ~/bin && curl -fsSL https://raw.githubusercontent.com/khahdihdz/muse-cookie/main/muse-cookie.sh -o ~/bin/muse-cookie && chmod 700 ~/bin/muse-cookie && ~/bin/muse-cookie
```

Yêu cầu: `bash`, `curl`. Nếu muốn dùng chức năng clipboard, cài ứng dụng Termux:API tương thích và chạy:

```bash
pkg install termux-api
```

### Cách sử dụng

1. Chạy `~/bin/muse-cookie`.
2. Chọn **1** để thêm tài khoản.
3. Nhập tên hồ sơ, sau đó dán cookie phiên Muse.ai của chính bạn. Nội dung cookie được nhập ở chế độ ẩn.
4. Dùng các mục **2–5** để liệt kê, kiểm tra phản hồi API, sao chép hoặc xóa hồ sơ.

Cookie phải chứa khóa phiên `hatch_sess`. Bạn cần tự lấy cookie từ phiên đăng nhập của mình trên trình duyệt; công cụ **không** tự đăng nhập, không trích xuất cookie từ trình duyệt và không cung cấp cookie cho người khác.

### Lưu trữ và bảo mật

- Cookie được lưu cục bộ tại `~/.config/muse-cookie/accounts/`.
- Thư mục được đặt quyền `700`, tệp cookie được đặt quyền `600`.
- Cookie không được ghi vào repository và không được gửi đến máy chủ của dự án.
- Khi chọn chức năng kiểm tra, cookie được gửi trực tiếp đến `https://muse.ai/api/auth/check` qua HTTPS. Chỉ sử dụng với tài khoản bạn sở hữu hoặc được ủy quyền.
- Cookie là thông tin xác thực nhạy cảm. Không chia sẻ, đăng ảnh chụp chứa cookie hoặc đưa cookie vào issue/log công khai. Xóa hoặc thu hồi phiên nếu cookie bị lộ.

**Lưu ý về kiểm tra phiên:** script chỉ hiển thị mã HTTP và nội dung phản hồi. HTTP 200 không mặc nhiên chứng minh phiên còn hợp lệ; hãy tự đọc phản hồi API. Endpoint và định dạng phản hồi có thể thay đổi theo Muse.ai.

### Gỡ cài đặt

Xóa script:

```bash
rm -f ~/bin/muse-cookie
```

Nếu muốn xóa cả cookie đã lưu (thao tác không thể hoàn tác):

```bash
rm -rf ~/.config/muse-cookie
```

### Miễn trừ

Dự án độc lập, không liên kết hoặc được Muse.ai bảo trợ. Người dùng chịu trách nhiệm tuân thủ điều khoản dịch vụ và pháp luật hiện hành. Phần mềm được cung cấp “nguyên trạng”, không bảo đảm hoạt động liên tục hoặc tương thích với các thay đổi từ Muse.ai.

## English

A Bash utility for **Termux on Android (no root required)** that manages Muse.ai session cookies explicitly supplied by the user.

### Features

- Add or update multiple cookie profiles.
- List saved profile names.
- Send a session-check request and display the HTTP status and API response.
- Copy a cookie to the Android clipboard when Termux:API is installed.
- Delete a locally stored profile.

### Quick install

Run in Termux:

```bash
mkdir -p ~/bin && curl -fsSL https://raw.githubusercontent.com/khahdihdz/muse-cookie/main/muse-cookie.sh -o ~/bin/muse-cookie && chmod 700 ~/bin/muse-cookie && ~/bin/muse-cookie
```

Requirements: `bash` and `curl`. Clipboard support additionally requires the compatible Termux:API app and `pkg install termux-api`.

### Usage

1. Run `~/bin/muse-cookie`.
2. Select **1** to add an account.
3. Enter a profile name and paste your own Muse.ai session cookie. Input is hidden.
4. Use menu options **2–5** to list, inspect the API response, copy, or delete a profile.

The cookie must contain the `hatch_sess` key. You must obtain it from your own authenticated browser session. This tool does not log in, extract browser cookies automatically, or provide cookies.

### Storage and security

- Cookies are stored locally in `~/.config/muse-cookie/accounts/`.
- Directory permissions are set to `700`; cookie files to `600`.
- Cookies are not committed to this repository or sent to the project maintainer.
- The check function sends the cookie directly to `https://muse.ai/api/auth/check` over HTTPS. Use it only with accounts you own or are authorized to access.
- Treat session cookies as credentials. Never share them or publish them in screenshots, issues, or logs. Revoke the session if a cookie is exposed.

**Session-check limitation:** the script only displays the HTTP status and response body. HTTP 200 alone does not prove that a session is valid. Inspect the API response yourself. Muse.ai may change the endpoint or response format.

### Uninstall

Remove the script:

```bash
rm -f ~/bin/muse-cookie
```

To also remove locally stored cookies (irreversible):

```bash
rm -rf ~/.config/muse-cookie
```

### Disclaimer

This is an independent project and is not affiliated with or endorsed by Muse.ai. Users are responsible for complying with applicable terms and laws. The software is provided “as is”, without guarantees of uninterrupted operation or compatibility with future Muse.ai changes.
