#!/data/data/com.termux/files/usr/bin/bash

# Muse.ai Cookie Manager for Termux
# Local account management only.
VERSION="1.3.1"
UPDATE_URL="https://raw.githubusercontent.com/khahdihdz/muse-cookie/main/muse-cookie.sh"

set -u

BASE="$HOME/.config/muse-cookie"
DB="$BASE/accounts"
BIN_DIR="$HOME/bin"
SHORTCUT="$BIN_DIR/muse"
PATH_MARKER="# muse-cookie-shortcut"
mkdir -p "$DB"
chmod 700 "$BASE" "$DB"

command -v curl >/dev/null 2>&1 || {
    echo "Cần cài curl: pkg install curl"
    exit 1
}

SELF_PATH=$(readlink -f "$0" 2>/dev/null || true)
UPDATE_TEMP="$BASE/.muse-cookie-update.$$"

update_script() {
    local quiet="${1:-no}" remote_version

    [ -n "$SELF_PATH" ] && [ -f "$SELF_PATH" ] || {
        [ "$quiet" = "yes" ] || echo "Không xác định được vị trí script hiện tại; bỏ qua cập nhật."
        return 1
    }

    if ! curl -fsSL --retry 2 --retry-delay 1 --connect-timeout 5 --max-time 20 "$UPDATE_URL" -o "$UPDATE_TEMP"; then
        rm -f -- "$UPDATE_TEMP"
        [ "$quiet" = "yes" ] || echo "Không thể kiểm tra cập nhật (kiểm tra mạng và thử lại)."
        return 1
    fi

    if ! grep -q '^# Muse.ai Cookie Manager for Termux$' "$UPDATE_TEMP" ||
       ! grep -q '^VERSION="' "$UPDATE_TEMP"; then
        rm -f -- "$UPDATE_TEMP"
        [ "$quiet" = "yes" ] || echo "Tệp cập nhật không hợp lệ; giữ nguyên bản hiện tại."
        return 1
    fi

    remote_version=$(sed -n 's/^VERSION="\([^"]*\)"/\1/p' "$UPDATE_TEMP" | head -n 1)

    if [ -z "$remote_version" ] || ! bash -n "$UPDATE_TEMP" >/dev/null 2>&1; then
        rm -f -- "$UPDATE_TEMP"
        [ "$quiet" = "yes" ] || echo "Bản cập nhật lỗi cú pháp hoặc thiếu phiên bản; giữ nguyên bản hiện tại."
        return 1
    fi

    if cmp -s "$SELF_PATH" "$UPDATE_TEMP"; then
        rm -f -- "$UPDATE_TEMP"
        [ "$quiet" = "yes" ] || echo "Bạn đang dùng bản mới nhất (v$VERSION)."
        return 0
    fi

    chmod 700 "$UPDATE_TEMP"
    if ! mv -f -- "$UPDATE_TEMP" "$SELF_PATH"; then
        rm -f -- "$UPDATE_TEMP"
        [ "$quiet" = "yes" ] || echo "Không thể thay thế script hiện tại; bản cũ vẫn được giữ."
        return 1
    fi

    if [ "$quiet" != "yes" ]; then
        echo "Đã cập nhật Muse Cookie: v$VERSION → v$remote_version"
        echo "Bản cũ tại vị trí này đã được thay thế; không tạo thêm bản cài trùng."
        echo "Đang khởi động lại phiên bản mới..."
    fi
    exec "$SELF_PATH"
}

update_script yes || true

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
    [ -n "$NAME" ] || { echo "Tên không hợp lệ."; return; }

    echo
    echo "Chọn định dạng cookie:"
    echo "1. Cookie Header (name=value; ...)"
    echo "2. JSON Cookie Export (dán nhiều dòng, kết thúc bằng dòng END)"
    read -rp "Định dạng [1]: " FORMAT
    [ -n "$FORMAT" ] || FORMAT=1

    local COOKIE="" LINE TMP_JSON TMP_COOKIE
    TMP_JSON="$BASE/.cookie-import.$$"
    TMP_COOKIE="$BASE/.cookie-normalized.$$"
    umask 077

    case "$FORMAT" in
        1)
            read -rsp "Cookie (nội dung sẽ được ẩn): " COOKIE
            echo
            ;;
        2)
            command -v jq >/dev/null 2>&1 || {
                echo "Cần jq để đọc JSON. Cài bằng lệnh: pkg install jq"
                return
            }
            echo "Dán toàn bộ JSON Cookie Export."
            echo "Nhập END trên một dòng riêng để hoàn tất (nội dung được ẩn)."
            echo "Đang chờ dữ liệu... Mỗi dấu • tương ứng một dòng đã nhận."
            : > "$TMP_JSON"
            local IMPORT_DONE="no"
            while IFS= read -r -s LINE; do
                if [ "$LINE" = "END" ]; then
                    IMPORT_DONE="yes"
                    break
                fi
                printf '%s\\n' "$LINE" >> "$TMP_JSON"
                printf '•'
            done
            echo

            if [ "$IMPORT_DONE" != "yes" ]; then
                rm -f -- "$TMP_JSON" "$TMP_COOKIE"
                echo "Đã kết thúc nhập trước khi nhận được END. Hãy thử lại."
                return
            fi

            if ! jq -e '

                (.cookies | type == "array") and
                ([.cookies[] | select((.name | type == "string") and
                                      (.value | type == "string"))] | length > 0)
            ' "$TMP_JSON" >/dev/null 2>&1; then
                rm -f -- "$TMP_JSON" "$TMP_COOKIE"
                echo "JSON không hợp lệ hoặc không có mảng cookies chứa name/value."
                return
            fi

            if ! jq -er '
                [.cookies[]
                 | select((.name | type == "string") and
                          (.value | type == "string") and
                          (.name | length > 0) and
                          (.value | length > 0))
                 | (.name + "=" + .value)]
                | join("; ")
            ' "$TMP_JSON" > "$TMP_COOKIE"; then
                rm -f -- "$TMP_JSON" "$TMP_COOKIE"
                echo "Không thể chuyển đổi JSON Cookie Export."
                return
            fi
            COOKIE=$(cat "$TMP_COOKIE")
            rm -f -- "$TMP_JSON" "$TMP_COOKIE"
            ;;
        *)
            echo "Định dạng không hợp lệ."
            return
            ;;
    esac

    if [[ ! "$COOKIE" =~ (^|\;[[:space:]]*)hatch_sess=([^\;[:space:]]+) ]]; then
        echo "Thiếu cookie hatch_sess."
        unset COOKIE
        return
    fi

    printf '%s\n' "$COOKIE" > "$DB/$NAME.cookie"
    chmod 600 "$DB/$NAME.cookie"
    unset COOKIE
    echo "Đã chuyển đổi và lưu cookie cho tài khoản: $NAME"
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

install_shortcut() {
    local rc_file shell_name
    mkdir -p "$BIN_DIR"

    if [ -e "$SHORTCUT" ] || [ -L "$SHORTCUT" ]; then
        if [ -L "$SHORTCUT" ] && [ "$(readlink -f "$SHORTCUT" 2>/dev/null)" = "$SELF_PATH" ]; then
            echo "Lệnh ngắn 'muse' đã được cài đặt."
        else
            read -rp "Đã tồn tại $SHORTCUT. Thay thế bằng lệnh muse-cookie? (y/N): " CONFIRM
            [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]] || {
                echo "Đã hủy, không thay đổi tệp hiện có."
                return
            }
            rm -f -- "$SHORTCUT"
            ln -s "$SELF_PATH" "$SHORTCUT" || {
                echo "Không thể tạo lệnh ngắn."
                return
            }
        fi
    else
        ln -s "$SELF_PATH" "$SHORTCUT" || {
            echo "Không thể tạo lệnh ngắn."
            return
        }
    fi

    shell_name=$(basename "${SHELL:-bash}")
    if [ "$shell_name" = "zsh" ]; then rc_file="$HOME/.zshrc"; else rc_file="$HOME/.bashrc"; fi
    touch "$rc_file"
    if ! grep -Fq "$PATH_MARKER" "$rc_file"; then
        printf '\nexport PATH="$HOME/bin:$PATH" %s\n' "$PATH_MARKER" >> "$rc_file"
    fi
    export PATH="$BIN_DIR:$PATH"
    echo "Đã cài lệnh ngắn: muse"
    echo "Mở terminal mới hoặc chạy: source $rc_file"
}

uninstall_tool() {
    local rc_file shell_name target

    echo
    echo "THAO TÁC NÀY SẼ XÓA:"
    echo "- Script Muse Cookie Manager đang cài: $SELF_PATH"
    echo "- Lệnh ngắn ~/bin/muse nếu nó trỏ đến script này"
    echo "- Dòng PATH do công cụ thêm vào hồ sơ shell"
    echo
    echo "Cookie đã lưu trong ~/.config/muse-cookie sẽ ĐƯỢC GIỮ NGUYÊN."
    read -rp "Nhập XOA để xác nhận gỡ toàn bộ script: " CONFIRM
    if [ "$CONFIRM" != "XOA" ]; then
        echo "Đã hủy. Không có tệp nào bị xóa."
        return
    fi

    if [ -z "$SELF_PATH" ] || [ ! -f "$SELF_PATH" ]; then
        echo "Không xác định được tệp script; dừng để tránh xóa nhầm."
        return
    fi

    if [ -L "$SHORTCUT" ]; then
        target=$(readlink -f "$SHORTCUT" 2>/dev/null || true)
        if [ "$target" = "$SELF_PATH" ]; then
            rm -f -- "$SHORTCUT"
        fi
    fi

    shell_name=$(basename "${SHELL:-bash}")
    if [ "$shell_name" = "zsh" ]; then rc_file="$HOME/.zshrc"; else rc_file="$HOME/.bashrc"; fi
    if [ -f "$rc_file" ] && grep -Fq "$PATH_MARKER" "$rc_file"; then
        sed -i "\|$PATH_MARKER|d" "$rc_file"
    fi

    rm -f -- "$SELF_PATH"
    rm -f -- "$UPDATE_TEMP"
    echo "Đã gỡ script và lệnh ngắn (nếu có). Cookie vẫn được giữ tại ~/.config/muse-cookie."
    echo "Đóng cửa sổ Termux này hoặc chạy exit."
    exit 0
}

while true; do
    clear
    echo "================================"
    echo "       MUSE.AI COOKIE MANAGER"
    echo "             v$VERSION"
    echo "================================"
    echo "1. Thêm / cập nhật tài khoản"
    echo "2. Danh sách tài khoản"
    echo "3. Kiểm tra cookie (hiển thị phản hồi API)"
    echo "4. Sao chép cookie"
    echo "5. Xóa tài khoản"
    echo "6. Cài lệnh ngắn (muse)"
    echo "7. Gỡ toàn bộ script và lệnh ngắn"
    echo "8. Kiểm tra cập nhật phiên bản"
    echo "0. Thoát"
    echo "================================"

    read -rp "Lựa chọn: " CHOICE
    case "$CHOICE" in
        1) add_account; pause ;;
        2) list_accounts; pause ;;
        3) test_account; pause ;;
        4) copy_cookie; pause ;;
        5) delete_account; pause ;;
        6) install_shortcut; pause ;;
        7) uninstall_tool ;;
        8) update_script no; pause ;;
        0) exit 0 ;;
        *) echo "Lựa chọn không hợp lệ."; sleep 1 ;;
    esac
done
