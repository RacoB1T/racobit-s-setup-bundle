#!/usr/bin/env bash
# deepseek.sh — DeepSeek Harness 安装模块

install_deepseek() {
    load_nvm

    if ! cmd_exists node || ! cmd_exists npm; then
        log_error "Node.js 或 npm 未找到，请先运行 node 模块"
        return 1
    fi

    if cmd_exists dsh && [ "${FORCE:-false}" != "true" ]; then
        log_skip "DeepSeek Harness (dsh) 已安装"
        return 0
    fi

    log_info "正在通过 npm 安装 @deepseek-ai/dsh ..."
    if ! npm install -g @deepseek-ai/dsh; then
        log_error "DeepSeek Harness 安装失败"
        return 1
    fi
    if ! cmd_exists dsh; then
        log_error "安装后未找到 dsh，请检查 npm 全局安装目录是否在 PATH 中"
        return 1
    fi
    log_success "DeepSeek Harness 安装完成"
}

verify_deepseek() {
    cmd_exists dsh
}
