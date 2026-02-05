# LTX-2 IAMCCS Combined Workflows

RunPod Serverless Docker image combining IAMCCS 13d (Long Video) and 13e (Audio+I2V) workflows.

## 🎯 Features

### From 13d (Long Video):
- 144 nodes - Most comprehensive
- AutoLink system
- LoRA Stack management
- GGUF acceleration
- Long video support (>10 seconds)
- Multiple video outputs

### From 13e (Audio + I2V):
- 72 nodes
- Whisper speech-to-text
- Audio file loading & sync
- GPU memory cleanup

## 🐳 Docker Image

```bash
docker pull kedimuzafer/ltx-iamccs-combined:latest
```

## 🚀 Quick Start

### Build
```bash
docker build -t kedimuzafer/ltx-iamccs-combined:latest .
```

### Run Locally
```bash
docker run --gpus all -p 8188:8188 kedimuzafer/ltx-iamccs-combined:latest
```

### Deploy to RunPod
```bash
# Push to registry
docker push kedimuzafer/ltx-iamccs-combined:latest

# Use RunPod template ID: to8r4upd6q
```

## 📦 What's Included

### Custom Nodes:
- ComfyUI-LTXVideo (Lightricks)
- rgthree-comfy (switches, muters)
- ComfyUI-KJNodes (VAELoaderKJ)
- ComfyUI-GGUF (acceleration)
- comfy_mtb (Whisper, audio)
- ComfyUI-Custom-Scripts (pysssss)
- ComfyUI-Easy-Use (GPU cleanup)
- **IAMCCS-nodes** (LoRA Stack, AutoLink, etc.)

### Models (~28GB):
- LTX-2 19B Distilled (~19GB)
- Gemma 3 12B FP4 Mixed (~6GB)
- Spatial Upscaler 2x (~950MB)
- LTX-Video GGUF Q8 (~2GB, optional)
- Whisper Base (~150MB)

## 🎬 Usage

Send workflow via API:

```json
{
  "input": {
    "workflow": {
      // Full workflow JSON here
    }
  }
}
```

Example workflows provided:
- `workflow-long-api.json` - 13d Long Video (42KB)
- `workflow-audio-api.json` - 13e Audio+I2V (15KB)

## ⚙️ Environment Variables

```bash
WORKFLOW_NAME=IAMCCS_LTX2_COMBINED
MAX_VIDEO_LENGTH=300
ENABLE_GGUF_ACCELERATION=true
WHISPER_MODEL=base
PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:512
```

## 💻 Hardware Requirements

- **Minimum**: A100 40GB
- **Recommended**: A100 80GB
- **Storage**: 50GB+

## 🙏 Credits

Workflows by **IAMCCS** (Carmine Cristallo Scalzi)
- Website: https://www.carminecristalloscalzi.com
- GitHub: https://github.com/IAMCCS
- Patreon: https://www.patreon.com/iamccs

## 📝 License

Docker configuration by kedimuzafer. Workflows by IAMCCS.
