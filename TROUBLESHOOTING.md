# 故障排除指南

## AI API 连接超时问题

### 问题描述
如果遇到以下错误：
```
ConnectTimeoutError: UND_ERR_CONNECT_TIMEOUT
Cannot connect to API: Connect Timeout Error
```

这表明无法连接到AI服务提供商的API端点。

### 常见原因和解决方案

#### 1. 网络环境问题
**症状**: 无法访问 Google 或 OpenAI 服务
**解决方案**:
- 检查网络连接是否正常
- 如果在中国大陆，可能需要配置代理或VPN
- 检查防火墙设置是否阻止了相关域名

#### 2. API Key 配置问题
**症状**: 认证失败或请求被拒绝
**解决方案**:
- 检查 `.env.local` 文件中的 API Key 是否正确
- 确认 API Key 是否有效且未过期
- 检查 API Key 的权限设置

#### 3. 超时设置过短
**症状**: 请求在短时间内超时
**解决方案**:
- 代码中已设置30秒超时，如果仍然超时，可能是网络延迟过高
- 考虑使用更快的网络连接

### 配置建议

#### 多提供商配置
建议配置多个AI提供商作为备用：

```json
[
  {
    "name": "primary_gemini",
    "apiKey": "your_gemini_api_key",
    "baseUrl": "https://generativelanguage.googleapis.com/v1beta",
    "model": ["gemini-2.5-pro", "gemini-2.0-flash"],
    "type": "google",
    "weight": 3,
    "retryCount": 3
  },
  {
    "name": "backup_openai",
    "apiKey": "your_openai_api_key",
    "baseUrl": "https://api.openai.com/v1",
    "model": ["gpt-4o", "gpt-4o-mini"],
    "type": "openai",
    "weight": 2,
    "retryCount": 2
  }
]
```

#### 环境变量配置
在 `.env.local` 文件中配置：

```bash
# AI 提供商配置（JSON 格式）
AI_PROVIDERS_CONFIG='[{"name":"gemini","apiKey":"your_key","baseUrl":"https://generativelanguage.googleapis.com/v1beta","model":"gemini-2.5-pro","type":"google","retryCount":3}]'

# 负载均衡策略
AI_LOAD_BALANCE_STRATEGY=random

# 队列配置
QUEUE_MAX_REQUESTS_PER_MINUTE=10
QUEUE_USER_WAIT_TIME_SECONDS=30
```

### 测试连接

#### 1. 检查网络连通性
```bash
# 测试 Google API 连通性
ping generativelanguage.googleapis.com

# 测试 OpenAI API 连通性
ping api.openai.com
```

#### 2. 测试 API 端点
```bash
# 使用 curl 测试（需要有效的 API Key）
curl -H "Authorization: Bearer YOUR_API_KEY" \
     "https://generativelanguage.googleapis.com/v1beta/models"
```

### 性能优化建议

1. **启用缓存**: 对于重复的请求，考虑启用响应缓存
2. **批量处理**: 将多个请求合并为一个批量请求
3. **异步处理**: 使用异步队列处理长时间运行的请求
4. **监控和日志**: 启用详细的日志记录以监控API性能

### 联系支持

如果问题仍然存在：
1. 检查项目的 GitHub Issues
2. 查看 AI SDK 的官方文档
3. 联系网络管理员检查网络配置
4. 确认 AI 服务提供商的服务状态

### 临时解决方案

如果急需使用，可以考虑：
1. 切换到其他可用的AI提供商
2. 使用本地模型（如果可用）
3. 降低请求频率，增加重试间隔
4. 使用更轻量级的模型以减少响应时间
