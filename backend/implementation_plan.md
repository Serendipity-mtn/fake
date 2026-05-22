# 运行 backend 项目

## 项目概述

backend_model 是一个基�?LLaVA 的多模态可解释伪造人脸检测器（CVPR 2025 Oral），提供 Gradio Demo 交互界面。项目需�?3 个服务协同工作：Controller、Gradio Web Server、Model Worker�?
## 环境信息

- **虚拟环境**: m2f2 (conda, Python 3.10.20, 位于 `F:\fake\backend\m2f2`)
- **GPU**: NVIDIA GeForce RTX 4060 Laptop GPU (8GB VRAM)
- **当前状�?*: 环境几乎为空，需要安装所有依�?
## 执行步骤

### Step 1: 安装依赖�?
项目基于 LLaVA-v1.5，核心依赖为 `pytorch==2.0.1+cu117` �?`torchvision==0.16.2`。但考虑�?Windows 兼容性和 RTX 4060 显卡，将使用 CUDA 11.8 版本�?PyTorch�?
```bash
# 1. 安装 PyTorch (CUDA 11.8)
conda run -n m2f2 pip install torch==2.0.1+cu118 torchvision==0.15.2+cu118 --index-url https://download.pytorch.org/whl/cu118

# 2. 安装项目本身 (�?editable 方式安装 llava �?
conda run -n m2f2 pip install -e .

# 3. 安装其他关键依赖
conda run -n m2f2 pip install transformers==4.37.0 h5py opencv-python gradio==4.16.0 gradio_client==0.8.1 accelerate==0.21.0 peft==0.10.0 bitsandbytes safetensors==0.4.3 sentencepiece==0.1.99 tokenizers==0.15.1 einops==0.6.1 timm==0.4.12 scikit-learn pandas numpy==1.26.4 pillow shortuuid markdown2 httpx uvicorn fastapi requests scipy efficientnet-pytorch scikit-image
```

> [!WARNING]
> **VRAM 限制**: RTX 4060 Laptop GPU 只有 8GB VRAM。完整的 LLaVA-v1.5-7b 模型大约需�?14GB+ VRAM（FP16）。我们需要使�?`--load-4bit` �?`--load-8bit` 量化来适配 8GB 显卡�?-bit 量化大约需�?5-6GB 显存�?
### Step 2: 下载模型权重

需要下载两样东西：

1. **CLIP Vision Tower 权重** �?放到 `utils/weights/` 目录
   - [Google Drive](https://drive.google.com/file/d/19oEpKB96xJVSrwkLV0ewje-W2dfBAR58/view)
   
2. **M2F2-Det Hugging Face 权重** �?放到 `checkpoints/` 目录
   - [Hugging Face](https://huggingface.co/CHELSEA234/llava-v1.5-7b-M2F2-Det)
   - 使用 `huggingface-cli download` �?`git lfs clone`

```bash
# 下载 HuggingFace 模型�?checkpoints 目录
conda run -n m2f2 pip install huggingface_hub[cli]
conda run -n m2f2 huggingface-cli download CHELSEA234/llava-v1.5-7b-M2F2-Det --local-dir F:\fake\backend\checkpoints\llava-v1.5-7b-M2F2-Det
```

> [!IMPORTANT]
> **CLIP Vision Tower 权重**需要从 Google Drive 手动下载（约 1.7GB），因为 Google Drive 的大文件不支持直接命令行下载。下载后放到 `F:\fake\backend\utils\weights\vision_tower.pth`�?>
> 如果 HuggingFace 下载速度太慢，可以考虑使用镜像�?`https://hf-mirror.com`�?
### Step 3: 启动 Gradio Demo�? 个进程）

依次启动三个服务�?
```bash
# 终端 1: 启动 Controller
conda run -n m2f2 python -m llava.serve.controller --host 0.0.0.0 --port 10000

# 终端 2: 启动 Gradio Web Server
conda run -n m2f2 python -m llava.serve.gradio_web_server --controller http://localhost:10000 --model-list-mode reload

# 终端 3: 启动 Model Worker (使用 4-bit 量化以适配 8GB 显卡)
conda run -n m2f2 python -m llava.serve.model_worker --host 0.0.0.0 --controller http://localhost:10000 --port 40000 --worker http://localhost:40000 --model-path ./checkpoints/llava-v1.5-7b-M2F2-Det --load-4bit
```

启动后访�?Gradio 页面（默�?http://localhost:7860），上传人脸图片并输�?"Determine the authenticity of this image" 即可使用�?
## ⚠️ 需要用户确�?
> [!IMPORTANT]
> 1. **CLIP Vision Tower 权重**: 需要从 Google Drive 手动下载 `vision_tower.pth`，你是否已经下载？或者需要我尝试�?gdown 工具下载�?> 2. **HuggingFace 模型下载**: 模型�?14GB，是否使�?HuggingFace 官方源？如果网速慢，可以用 hf-mirror.com 镜像�?> 3. **4-bit 量化**: 8GB 显存需要量化加载，这会略微降低精度但可以运行。是否同意？

## 验证计划

- 确认三个服务都正常启动（无报错）
- 访问 Gradio 页面 http://localhost:7860 确认 UI 可用
- 用示例图片测试推理功�?