# Enable Chrome AI

在 Google Chrome 中启用 Gemini、AI 历史搜索和 DevTools AI 功能，无需清理数据或重新安装。

## 功能说明

通过修改 Chrome 配置文件启用内置 AI 功能，无需设置浏览器标志。

## 环境要求

- Python 3.13+ (Python 版本)
- 已安装 Google Chrome (Stable/Canary/Dev/Beta)

## 使用方法

### Windows 用户（推荐）

直接运行 PowerShell 脚本：

```powershell
.\patch_chrome.ps1
```

### 跨平台用户（Python）

1. 安装依赖：
   ```bash
   pip install psutil
   ```

2. 运行脚本：
   ```bash
   python main.py
   ```

## 注意事项

- 脚本会自动关闭并重启 Chrome
- 请先运行过一次 Chrome 以生成配置文件
- 建议提前备份 Chrome 用户数据文件夹
