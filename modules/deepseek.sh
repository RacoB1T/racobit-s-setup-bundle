#!/usr/bin/env bash
# deepseek.sh — DeepSeek Harness 安装模块

install_deepseek() (
    load_nvm
    if ! cmd_exists node || ! cmd_exists npm; then
        log_error "Node.js 或 npm 未找到，请先运行 node 模块"
        return 1
    fi

    local npm_prefix
    if ! npm_prefix=$(npm prefix -g) || [ -z "$npm_prefix" ]; then
        log_error "无法确定 DeepSeek Harness 的 npm 全局安装路径"
        return 1
    fi
    export PATH="$npm_prefix/bin:$PATH"

    local npm_flags=(--bin-links)
    if npm config list --long | grep -E '^allow-scripts[[:space:]]*=' >/dev/null; then
        npm_flags+=(--allow-scripts=@deepseek-ai/dsh-subprocess-local,koffi,node-pty,protobufjs)
    fi

    if ! install_npm_cli deepseek @deepseek-ai/dsh dsh "${npm_flags[@]}"; then
        return 1
    fi
    if ! dsh --version; then
        log_error "dsh 无法启动，请检查当前 Node.js 版本是否满足 DeepSeek Harness 的要求"
        return 1
    fi
)
