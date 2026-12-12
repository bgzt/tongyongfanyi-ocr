# 通用翻译 Together —— 独立 OCR / 识图模型包

这是 Minecraft 客户端模组 [通用翻译 Together](https://github.com/bgzt/mc-tongyongfanyi-mod) 的**独立识图/OCR 模型包**仓库，与翻译模型包仓库分开存放。

## 用途

模组设置页打开「视觉功能」总开关后，会自动检测当前翻译模型是否带视觉能力：

- **带视觉**：直接用视觉模型识别截图；
- **纯文本模型**：必须走 OCR，模组会检查本地是否已有本仓库的模型包，没有就自动从本仓库的 [Releases](https://github.com/bgzt/tongyongfanyi-ocr/releases) 下载，并显示下载进度。下载期间翻译等其他功能不受影响，只是识图暂不可用。

## 模型

| 文件 | 模型 | 说明 |
|---|---|---|
| `tongyongfanyi-model-ocr-qwen35-0.8b.zip` | 官方 Qwen3.5 0.8B 视觉版（Q8_0，含 projector 视觉塔） | Ollama 模型名 `tyfy-ocr:qwen35-0.8b` |

Manifest 层（来自 Ollama 官方 `qwen3.5:0.8b`）：projector 197.7 MB + model 774.2 MB + draft 288.8 MB + template/license/params，共约 **1.23 GB**。

## License

模型 **Qwen3.5** 版权归阿里通义千问所有，遵循其官方 **Apache-2.0** 模型协议（见 [Qwen/Qwen3.5-0.8B](https://huggingface.co/Qwen/Qwen3.5-0.8B)）。本仓库的说明文档以 Apache-2.0 开源。
