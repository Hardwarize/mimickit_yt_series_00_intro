FROM python:3.10

WORKDIR /workspace

RUN apt-get update && apt-get install -y \
    build-essential \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    libxrandr-dev \
    libxinerama-dev \
    libxcursor-dev \
    libxi-dev \
    libx11-dev \
    && rm -rf /var/lib/apt/lists/*

RUN pip install "newton[examples]==1.6.1"

# 2. Copy ONLY the requirements file and install the dependencies
COPY MimicKit/requirements.txt /workspace/requirements.txt
RUN pip install -r /workspace/requirements.txt

# To avoid AttributeError: module 'warp.config' has no attribute 'verbose' https://github.com/NVIDIA/warp/issues/1905
#RUN pip install "warp-lang==1.12.0"
RUN pip install onnx onnxscript

RUN pip install "mujoco-warp~=3.12.0" "mujoco~=3.12.0"

RUN apt-get update && apt-get install -y libusb-1.0-0
RUN pip install tensorboard

CMD ["/bin/bash"]