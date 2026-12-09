#!/usr/bin/env bash
# antigravity.sh — Google Antigravity CLI 安装和更新模块

install_antigravity() (
    local bin_dir="$HOME/.local/bin"
    local binary="$bin_dir/agy"

    if [ "${FORCE:-false}" != "true" ]; then
        if "$binary" --version &>/dev/null; then
            if auto_update_enabled antigravity && [ ! -L "$binary" ]; then
                log_info "正在检查 Antigravity CLI 更新 ..."
                if ! "$binary" update </dev/null || ! "$binary" --version; then
                    log_error "Antigravity CLI 更新或版本验证失败"
                    return 1
                fi
            else
                log_skip "Antigravity CLI (agy) 已安装"
            fi
            return 0
        elif agy --version &>/dev/null; then
            log_skip "已在 PATH 中找到 Antigravity CLI (agy)"
            return 0
        fi
    fi

    if ! cmd_exists curl && ! pkg_install curl; then
        return 1
    fi

    local work_dir
    if ! mkdir -p "$bin_dir" || ! work_dir=$(mktemp -d "$bin_dir/.antigravity.XXXXXX"); then
        log_error "无法在 $bin_dir 创建 Antigravity CLI 安装目录"
        return 1
    fi
    trap 'rm -f -- "$work_dir/install.sh"; rmdir -- "$work_dir" 2>/dev/null || true' EXIT

    log_info "正在从 Google 官方源安装 Antigravity CLI ..."
    if ! curl -fsSL https://antigravity.google/cli/install.sh -o "$work_dir/install.sh"; then
        log_error "无法下载 Antigravity CLI 安装脚本，请检查网络或代理"
        return 1
    fi

    # 官方安装器会跳过已有二进制，先备份以便安装失败时恢复。
    local backup="$work_dir/agy"
    if [ -f "$binary" ] || [ -L "$binary" ]; then
        if ! mv -T -- "$binary" "$backup"; then
            log_error "无法备份已有的 Antigravity CLI"
            return 1
        fi
    fi

    if bash "$work_dir/install.sh" && "$binary" --version; then
        rm -f -- "$backup"
        return 0
    fi

    log_error "Antigravity CLI 安装或版本验证失败"
    if [ -e "$backup" ] || [ -L "$backup" ]; then
        if ! mv -fT -- "$backup" "$binary"; then
            log_error "无法恢复旧版本，备份保留在 $backup"
        fi
    else
        rm -f -- "$binary"
    fi
    return 1
)
