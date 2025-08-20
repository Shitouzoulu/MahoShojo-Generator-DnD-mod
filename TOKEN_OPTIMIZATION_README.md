# Token 优化和错误解决方案

## 问题描述

你遇到的错误 `AbortError: This operation was aborted` 确实与AI输入token过长有关。主要问题包括：

1. **系统提示词过长**：包含了详细的JSON schema、16个问卷问题和复杂的概念解释
2. **超时设置过短**：原来只有30秒超时，对于复杂任务不够
3. **Token使用效率低**：prompt构建策略不够优化

## 已实施的优化

### 1. 简化系统提示词
- 将原来100+行的详细说明简化为核心概念
- 移除了重复的问卷问题列表
- 保留了关键的功能要求

### 2. 增加超时时间
- 从30秒增加到60秒
- 给AI模型更多时间处理复杂请求

### 3. 优化Prompt构建
- 分离系统提示词和用户提示词
- 减少重复的token使用
- 更清晰的prompt结构

## 使用方法

### 1. 设置环境变量
运行以下命令之一来创建环境配置文件：

**Windows (批处理):**
```cmd
setup-local-env.bat
```

**PowerShell:**
```powershell
.\setup-local-env.ps1
```

### 2. 配置API密钥
1. 访问 [Google AI Studio](https://makersuite.google.com/app/apikey)
2. 创建新的API密钥
3. 编辑 `.env.local` 文件，替换 `your_gemini_api_key_here`

### 3. 启动项目
```bash
npm run dev
# 或
yarn dev
# 或
bun dev
```

## 推荐配置

### Gemini 2.5 Flash (推荐)
- **优势**：token限制更宽松，响应速度快
- **配置**：使用 `gemini-2.5-flash` 模型
- **模式**：启用 `json` 模式以获得更好的结构化输出

### 备用方案
如果Gemini不可用，可以配置OpenAI作为备用：
- 使用 `gpt-4o-mini` 或 `gpt-4o` 模型
- 同样启用 `json` 模式

## 故障排除

### 如果仍然遇到超时错误
1. 检查网络连接
2. 确认API密钥有效
3. 尝试减少问卷答案的长度（每个答案不超过120字）
4. 检查是否有防火墙阻止API请求

### 如果遇到Token限制错误
1. 确认使用的是Gemini 2.5 Flash模型
2. 检查系统提示词是否过长
3. 考虑进一步简化schema描述

## 性能优化建议

1. **使用Gemini 2.5 Flash**：相比Pro版本，Flash在保持质量的同时响应更快
2. **启用JSON模式**：确保AI输出符合预期的数据结构
3. **合理设置重试次数**：建议设置为2-3次，避免过度重试
4. **监控Token使用**：定期检查API使用情况

## 联系支持

如果问题仍然存在，请：
1. 检查控制台日志获取详细错误信息
2. 确认环境变量配置正确
3. 验证API密钥权限和配额
