# AI 超级智能体项目

这是一个基于 Spring AI 的 AI 应用示例项目，包含 AI 恋爱大师、通用超级智能体、RAG 知识库、工具调用和 MCP 图片搜索服务等功能。

## 功能

- AI 恋爱大师：支持多轮对话、对话记忆、结构化输出和知识库问答。
- AI 超级智能体：基于 ReAct 思路进行任务规划，并可调用工具完成复杂任务。
- 工具调用：包含联网搜索、网页抓取、文件操作、资源下载、终端操作和 PDF 生成。
- RAG 能力：支持本地文档加载、文本切分、关键词增强、查询改写和向量检索。
- MCP 服务：提供独立的图片搜索 MCP Server 示例。
- 前端应用：基于 Vue + Vite，提供首页、恋爱大师、超级智能体和 MCP 图片搜索页面。

## 技术栈

- Java 21
- Spring Boot 3
- Spring AI
- LangChain4j
- PgVector
- Ollama
- DashScope
- Vue 3
- Vite

## 项目结构

```text
.
├── src/                              # 后端主应用
│   ├── main/java/com/yuaiagent
│   └── main/resources
├── yu-image-search-mcp-server/       # 图片搜索 MCP Server
│   └── src/main/java/com/yuimagesearchmcpserver
├── yu-ai-agent-frontend/             # Vue 前端
└── pom.xml
```

## 后端启动

配置环境变量后启动主应用：

```bash
export DASHSCOPE_API_KEY=your-api-key
./mvnw spring-boot:run
```

Windows PowerShell：

```powershell
$env:DASHSCOPE_API_KEY="your-api-key"
.\mvnw.cmd spring-boot:run
```

默认访问地址：

- 后端接口：`http://localhost:8123/api`
- Knife4j 文档：`http://localhost:8123/api/doc.html`
- OpenAPI：`http://localhost:8123/api/v3/api-docs`

## 前端启动

```bash
cd yu-ai-agent-frontend
npm install
npm run dev
```

## MCP 服务启动

```bash
cd yu-image-search-mcp-server
./mvnw spring-boot:run
```

Windows PowerShell：

```powershell
cd yu-image-search-mcp-server
.\mvnw.cmd spring-boot:run
```

也可以使用根目录下的 `start-mcp-demo.ps1` 或 `start-mcp-demo.cmd` 辅助启动示例服务。

## 构建

后端：

```bash
./mvnw clean package
```

MCP Server：

```bash
cd yu-image-search-mcp-server
./mvnw clean package
```

前端：

```bash
cd yu-ai-agent-frontend
npm run build
```
