#!/data/data/com.termux/files/usr/bin/bash

# Muse.ai Cookie Manager for Termux
# Local account management only.

set -u

BASE="$HOME/.config/muse-cookie"
DB="$BASE/accounts"
mkdir -p "$DB"
chmod 700 "$BASE" "$DB"

command -v curl >/dev/null 2>&1 || {
    echo "Cần cài curl: pkg install curl"
    exit 1
}

pause() {
    echo
    read -rp "Nhấn Enter để tiếp tục..."
}

list_accounts() {
    echo
    echo "=== TÀI KHOẢN ĐÃ LƯU ==="
    local i=0
    for f in "$DB"/*.cookie; do
        [ -f "$f" ] || continue
        i=$((i + 1))
        echo "$i. $(basename "$f" .cookie)"
    done
    [ "$i" -eq 0 ] && echo "Chưa có tài khoản."
}

select_account() {
    list_accounts
    echo
    read -rp "Tên tài khoản: " NAME
    NAME=$(printf '%s' "$NAME" | tr -cd 'a-zA-Z0-9_-')
    [ -n "$NAME" ] || return 1
    FILE="$DB/$NAME.cookie"
    [ -f "$FILE" ] || return 1
    return 0
}

add_account() {
    echo
    read -rp "Tên tài khoản: " NAME
    NAME=$(printf '%s' "$NAME" | tr -cd 'a-zA-Z0-9_-')

    [ -n "$NAME" ] || {
        echo "Tên không hợp lệ."
        return
    }

    echo "Nhập cookie Muse.ai (nội dung sẽ được ẩn):"
    read -rsp "Cookie: " COOKIE
    echo

    if [[ ! "$COOKIE" =~ (^|\;[[:space:]]*)hatch_sess=([^\;[:space:]]+) ]]; then
        echo "Thiếu cookie hatch_sess."
        unset COOKIE
        return
    fi

    umask 077
    printf '%s\n' "$COOKIE" > "$DB/$NAME.cookie"
    chmod 600 "$DB/$NAME.cookie"
    unset COOKIE

    echo "Đã lưu tài khoản: $NAME"
}

test_account() {
    select_account || {
        echo "Không tìm thấy tài khoản."
        return
    }

    echo "Đang gửi yêu cầu kiểm tra phiên Muse.ai..."
    echo "Lưu ý: HTTP 200 không tự chứng minh cookie còn đăng nhập."

    COOKIE=$(cat "$FILE")
    RESULT=$(curl -sS --max-time 20 \
        -w '\n%{http_code}' \
        -X POST "https://muse.ai/api/auth/check" \
        -H "Content-Type: application/json" \
        -H "Cookie: $COOKIE" \
        --data '{}' 2>&1)
    CURL_STATUS=$?
    unset COOKIE

    if [ "$CURL_STATUS" -ne 0 ]; then
        echo "Lỗi kết nối curl:"
        printf '%s\n' "$RESULT"
        return
    fi

    CODE=$(printf '%s\n' "$RESULT" | tail -n 1)
    BODY=$(printf '%s\n' "$RESULT" | sed '$d')

    echo "HTTP: $CODE"
    echo "Phản hồi:"
    printf '%s\n' "$BODY" | head -c 1500
    echo
    echo "Hãy đối chiếu phản hồi API để xác nhận trạng thái phiên."
}

copy_cookie() {
    select_account || {
        echo "Không tìm thấy tài khoản."
        return
    }

    if command -v termux-clipboard-set >/dev/null 2>&1; then
        termux-clipboard-set < "$FILE"
        echo "Đã sao chép cookie vào clipboard."
    else
        echo "Cần cài ứng dụng Termux:API và chạy pkg install termux-api."
    fi
}

delete_account() {
    select_account || {
        echo "Không tìm thấy tài khoản."
        return
    }

    read -rp "Xác nhận xóa $NAME? (y/N): " CONFIRM
    if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
        rm -f -- "$FILE"
        echo "Đã xóa cookie cục bộ."
    fi
}

while true; do
    clear
    echo "================================"
    echo "       MUSE.AI COOKIE MANAGER"
    echo "================================"
    echo "1. Thêm / cập nhật tài khoản"
    echo "2. Danh sách tài khoản"
    echo "3. Kiểm tra cookie (hiển thị phản hồi API)"
    echo "4. Sao chép cookie"
    echo "5. Xóa tài khoản"
    echo "0. Thoát"
    echo "================================"

    read -rp "Lựa chọn: " CHOICE
    case "$CHOICE" in
        1) add_account; pause ;;
        2) list_accounts; pause ;;
        3) test_account; pause ;;
        4) copy_cookie; pause ;;
        5) delete_account; pause ;;
        0) exit 0 ;;
        *) echo "Lựa chọn không hợp lệ."; sleep 1 ;;
    esac
done
