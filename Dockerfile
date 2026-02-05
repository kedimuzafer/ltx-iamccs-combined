# RunPod Serverless Worker - LTX-2 Combined (Long Video + Audio)
# IAMCCS 13d + 13e workflows - Full featured
FROM runpod/worker-comfyui:5.5.1-base

# Update ComfyUI core to latest (Required for LTX-2)
RUN cd /comfyui && \
    git fetch origin && \
    git reset --hard origin/master && \
    pip install --upgrade pip && \
    pip install -r requirements.txt

# ============================================================================
# CORE LTX-VIDEO SUPPORT
# ============================================================================

# Install LTX-Video Custom Nodes
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/Lightricks/ComfyUI-LTXVideo.git && \
    cd ComfyUI-LTXVideo && \
    pip install -r requirements.txt

# ============================================================================
# WORKFLOW MANAGEMENT & ROUTING (13d + 13e)
# ============================================================================

# Install rgthree-comfy (Any Switch, Fast Groups Muter) - BOTH workflows
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/rgthree/rgthree-comfy.git && \
    cd rgthree-comfy && \
    pip install -r requirements.txt 2>/dev/null || true

# Install ComfyUI-KJNodes (VAELoaderKJ) - BOTH workflows
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/kijai/ComfyUI-KJNodes.git && \
    cd ComfyUI-KJNodes && \
    pip install -r requirements.txt

# ============================================================================
# LONG VIDEO SUPPORT (13d)
# ============================================================================

# Install ComfyUI GGUF support (for GGUF acceleration)
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/city96/ComfyUI-GGUF.git && \
    cd ComfyUI-GGUF && \
    pip install -r requirements.txt 2>/dev/null || true

# ============================================================================
# AUDIO SUPPORT (13e)
# ============================================================================

# Install FFmpeg for audio processing
RUN apt-get update && \
    apt-get install -y ffmpeg libsndfile1 && \
    rm -rf /var/lib/apt/lists/*

# Install mtb nodes (Whisper, Audio To Text) - CRITICAL FOR 13e!
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/melMass/comfy_mtb.git && \
    cd comfy_mtb && \
    pip install -r requirements.txt && \
    pip install openai-whisper soundfile librosa

# Install ComfyUI-pysssss (ShowText for debugging)
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/pythongosssss/ComfyUI-Custom-Scripts.git && \
    cd ComfyUI-Custom-Scripts && \
    pip install -r requirements.txt 2>/dev/null || true

# Install ComfyUI-Easy-Use (cleanGpuUsed for memory management)
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/yolain/ComfyUI-Easy-Use.git && \
    cd ComfyUI-Easy-Use && \
    pip install -r requirements.txt 2>/dev/null || true

# ============================================================================
# IAMCCS CUSTOM NODES
# ============================================================================

# Install IAMCCS custom nodes (LoRA Stack, WanImageMotion, AutoLink, etc.)
RUN cd /comfyui/custom_nodes && \
    git clone https://github.com/IAMCCS/IAMCCS-nodes.git && \
    cd IAMCCS-nodes && \
    pip install -r requirements.txt 2>/dev/null || true

# ============================================================================
# MODELS DOWNLOAD
# ============================================================================

# Download Model 1: LTX-2 19B Distilled (~19GB)
RUN comfy model download \
    --url https://huggingface.co/Lightricks/LTX-2/resolve/main/ltx-2-19b-distilled.safetensors \
    --relative-path models/checkpoints/LTX-2 \
    --filename ltx-2-19b-distilled.safetensors

# Download Model 2: Gemma 3 12B Text Encoder FP4 Mixed (~6GB)
RUN comfy model download \
    --url https://huggingface.co/Comfy-Org/ltx-2/resolve/main/split_files/text_encoders/gemma_3_12B_it_fp4_mixed.safetensors \
    --relative-path models/text_encoders \
    --filename gemma_3_12B_it_fp4_mixed.safetensors

# Download Model 3: Spatial Upscaler 2x (~950MB)
RUN comfy model download \
    --url https://huggingface.co/Lightricks/LTX-2/resolve/main/ltx-2-spatial-upscaler-x2-1.0.safetensors \
    --relative-path models/latent_upscale_models \
    --filename ltx-2-spatial-upscaler-x2-1.0.safetensors

# Download GGUF model for acceleration (13d - optional but recommended)
RUN comfy model download \
    --url https://huggingface.co/city96/LTX-Video-gguf/resolve/main/ltx-video-2b-v0.9-Q8_0.gguf \
    --relative-path models/diffusion_models \
    --filename ltx-video-2b-v0.9-Q8_0.gguf 2>/dev/null || \
    echo "ℹ️  GGUF model download optional - using standard model"

# Pre-download Whisper model for audio (13e)
RUN python3 -c "import whisper; whisper.load_model('base')" 2>/dev/null || \
    echo "ℹ️  Whisper will download on first use"

# ============================================================================
# WORKFLOWS
# ============================================================================

# Workflows are sent via API request, no need to copy
# Test workflows available in repo:
#   - workflow-long-api.json (13d - Long Video)
#   - workflow-audio-api.json (13e - Audio + I2V)

# ============================================================================
# CONFIGURATION
# ============================================================================

# Environment variables
ENV WORKFLOW_NAME="IAMCCS_LTX2_COMBINED" \
    WORKFLOW_VERSION="v1" \
    FEATURES="AutoLink,ExtensionModule,LoRAStack,GGUF,Whisper,audio_sync,long_video" \
    MAX_VIDEO_LENGTH="300" \
    ENABLE_GGUF_ACCELERATION="true" \
    WHISPER_MODEL="base" \
    ENABLE_AUDIO_ANALYSIS="true"

# Increase shared memory for long video processing
ENV PYTORCH_CUDA_ALLOC_CONF="max_split_size_mb:512"

# Create workflows directory if not exists
RUN mkdir -p /comfyui/workflows

# The handler is included in the base image
# Supports both workflows via API workflow selection

WORKDIR /comfyui

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8188/ || exit 1
