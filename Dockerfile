FROM debian:stable-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        curl ca-certificates bash sed socat && \
    rm -rf /var/lib/apt/lists/*

# 安装下载器（强制 x86 架构）
RUN curl -sL https://dl.zhongbai233.com/installer.sh -o /installer.sh && \
    sed -i 's/\$(uname -m)/x86_64/g' /installer.sh && \
    bash /installer.sh

# 启动脚本：自动查找可执行文件 + 端口转发
RUN printf '%s\n' \
    '#!/bin/bash' \
    'set -e' \
    'EXEC=$(find / -maxdepth 4 -type f -executable -name "tomato-novel-downloader*" 2>/dev/null | head -1)' \
    'if [ -z "$EXEC" ]; then echo "❌ 找不到下载器文件"; exit 1; fi' \
    'echo "✔ 启动下载器: $EXEC"' \
    '$EXEC &' \
    'sleep 2' \
    'exec socat TCP-LISTEN:8080,fork,reuseaddr TCP:127.0.0.1:18423' \
    > /start.sh && chmod +x /start.sh

EXPOSE 8080
CMD ["/start.sh"]
