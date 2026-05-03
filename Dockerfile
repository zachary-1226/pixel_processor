# 第一阶段：构建阶段，使用轻量级的 Go 官方镜像
FROM golang:1.26.2-alpine AS builder

# 安装构建可能需要的系统级基础工具
RUN apk add --no-cache git gcc musl-dev

# 设定工作目录为 /app
WORKDIR /app

# 拷贝当前目录下的所有文件（包含 .git 目录）到容器的 /app 目录下
COPY . /app

# 进入源码所在目录下载依赖并完成编译
WORKDIR /app/src
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o /app/pixel_processor_app ./cmd/pixel_processor.go

# 第二阶段：运行阶段
FROM alpine:latest

# 设定运行阶段的工作目录
WORKDIR /app

# 从构建阶段中拷贝编译好的二进制文件
COPY --from=builder /app/pixel_processor_app /app/app

# 暴露服务端口（根据 .env.example 默认端口为 81）
EXPOSE 81

# 容器启动后运行服务
CMD ["./app"]
