# Discourse 项目摘要

## 一、项目概述

**Discourse** 是一个 100% 开源的社区论坛平台，由 Civilized Discourse Construction Kit, Inc. 开发维护。该平台已历经十年实战检验，为全球众多知名社区提供服务。

**核心功能：**
- 💬 讨论主题创建与管理
- ⚡️ 内置实时聊天功能
- 🎨 丰富的主题定制系统
- 🤖 插件扩展机制（支持 AI 聊天机器人、数据分析等）

---

## 二、技术栈

| 层级 | 技术 | 版本要求 |
|------|------|----------|
| 后端框架 | Ruby on Rails | 8.0.x |
| 前端框架 | Ember.js | 6.10.1 |
| 数据库 | PostgreSQL | 13+ |
| 缓存/队列 | Redis | 7+ |
| 任务队列 | Sidekiq | 7.3.10+ |
| 语言 | Ruby | 3.4+ |
| 语言 | Node.js | 20+ |
| 包管理 | pnpm | 10+ |

---

## 三、项目结构

```
discourse-source/
├── app/                    # Rails 应用代码
│   ├── jobs/               # 后台任务
│   ├── models/             # ActiveRecord 模型
│   └── views/              # 视图模板
├── bin/                    # 命令行工具
│   ├── docker/             # Docker 开发脚本
│   ├── rails, rake, rspec  # Rails 相关命令
│   └── ember-cli, dev      # 前端开发命令
├── config/                 # 配置文件
│   ├── application.rb      # Rails 应用配置
│   ├── routes.rb           # 路由定义
│   └── site_settings.yml   # 站点设置
├── frontend/               # Ember 前端代码
│   ├── discourse/          # 主前端应用
│   ├── discourse-types/    # TypeScript 类型定义
│   └── custom-proxy/       # 自定义代理
├── lib/                    # 核心工具库
│   ├── auth/               # 认证模块
│   ├── email/              # 邮件处理
│   ├── plugin/             # 插件系统
│   ├── service/            # 服务对象
│   └── ...                 # 其他工具类
├── plugins/                # 插件目录
│   ├── chat/               # 聊天插件
│   ├── automation/         # 自动化插件
│   ├── discourse-ai/       # AI 插件
│   └── ...                 # 官方/社区插件
├── spec/                   # 测试代码
│   ├── requests/           # API 测试
│   ├── system/             # 系统测试
│   └── ...                 # 单元/集成测试
└── themes/                 # 主题系统
    ├── foundation/         # 基础主题
    └── horizon/            # 官方主题
```

---

## 四、核心模块说明

### 4.1 认证系统
- **OmniAuth** 集成：支持 GitHub、Facebook、Twitter、Google OAuth2
- **Guardian 类**：权限控制核心 (`lib/guardian.rb`)
- **API Key 管理**：支持 API 令牌认证

### 4.2 数据库模型
| 模型 | 说明 |
|------|------|
| `User` | 用户信息 |
| `Topic` | 讨论主题 |
| `Post` | 帖子内容 |
| `Category` | 分类管理 |
| `Group` | 用户组 |
| `Tag` | 标签系统 |
| `Badge` | 徽章系统 |

### 4.3 插件系统
- **架构**：可插拔设计，支持热加载
- **官方插件**：Chat、AI、OAuth2、OpenID Connect、数据探索等
- **开发模式**：完整的插件 API 和扩展点

### 4.4 服务对象
- 业务逻辑抽取到 `app/services/`
- 遵循单一职责原则
- 支持事务管理和错误处理

---

## 五、开发与测试

### 5.1 启动命令
```bash
# 开发模式
pnpm dev

# 仅后端
RAILS_ENV=development bin/rails server

# 仅前端
bin/ember-cli server --environment=development
```

### 5.2 测试命令
```bash
# Ruby 测试
bin/rspec spec/path/file_spec.rb

# JavaScript 测试
bin/qunit path/to/test-file.js

# 代码检查
bin/lint path/to/file
bin/lint --fix path/to/file
```

### 5.3 开发环境要求
- **Docker/Dev Container**（推荐）
- **macOS/Linux/Ubuntu/Debian**
- **Windows**（WSL2）

---

## 六、安全规范

| 安全领域 | 规范要求 |
|----------|----------|
| XSS 防护 | 使用 `{{}}` 转义，`sanitize`/`cook` 清理 |
| 认证授权 | Guardian 类控制，POST/PUT/DELETE 状态变更 |
| CSRF | `protect_from_forgery` 保护 |
| 输入验证 | 客户端+服务端双重验证，强参数过滤 |
| 敏感数据 | `client_secret` 仅服务端存储 |

---

## 七、关键配置文件

| 文件路径 | 用途 |
|----------|------|
| `config/routes.rb` | 路由定义 |
| `config/site_settings.yml` | 站点设置 |
| `lib/guardian.rb` | 权限控制 |
| `lib/search.rb` | 搜索功能 |
| `lib/rate_limiter.rb` | 限流控制 |

---

## 八、许可证与贡献

- **许可证**：GNU General Public License Version 2.0
- **贡献流程**：签署 CLA → 阅读 CONTRIBUTING.md → 提交 PR
- **安全报告**：参考 `docs/SECURITY.md`

---

## 九、AI Agent 开发指南

### 9.1 工具使用
- JavaScript：`pnpm`
- Ruby：`bundle`
- 优先使用 `bin/` 目录下的包装脚本

### 9.2 代码规范
- JavaScript：FormKit 表单、BEM CSS 命名
- 字符串：可翻译（使用占位符），句子大小写
- 测试：Ruby 使用 `fab!` 替代 `let()`

### 9.3 数据库最佳实践
- 使用 `includes()`/`preload()` 防止 N+1 查询
- 大数据集使用 `find_each()`/`in_batches()`
- 批量操作使用 `update_all`/`delete_all`

---

## 十、快速参考

| 资源 | 链接 |
|------|------|
| 官方网站 | [discourse.org](https://www.discourse.org/) |
| 支持社区 | [meta.discourse.org](https://meta.discourse.org/) |
| 安装指南 | `docs/INSTALL.md` |
| 开发文档 | [Developer Guides](https://meta.discourse.org/c/documentation/developer-guides/56) |
