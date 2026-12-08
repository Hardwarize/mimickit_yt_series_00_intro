# mimickit_yt_series_00_intro

This repo contains the code required to reproduce the training from the intro video of the MimicKit series on YouTube.

## 1. Clone MimicKit

First, clone the MimicKit repository and check out the exact commit used in the video to avoid breaking changes from future updates:

```bash
git clone https://github.com/xbpeng/MimicKit.git
cd MimicKit
git checkout a2c4152
```

## 2. Download and Prepare the Data

Next, download the required MimicKit data (motion files, robot models, assets, etc.):

1. Download the assets and motion data from [here](https://1sfu-my.sharepoint.com/:u:/g/personal/xbpeng_sfu_ca/EclKq9pwdOBAl-17SogfMW0Bved4sodZBQ_5eZCiz9O--w?e=bqXBaa).
2. Place the downloaded `MimicKit_Data.zip` file inside `MimicKit/data/`.
3. Merge the contents of the zip file with the existing `data/` folder. You can do this manually, or run this single command from inside the `data/` folder:

```bash
unzip -o MimicKit_Data.zip && rsync -a MimicKit_Data/ . && rm -rf MimicKit_Data
```

4. Move `ground_texture.png` from the root of this repository into `MimicKit/data/assets/` (this file is missing from the zip archive).

Your folder structure should now look like this:

```text
mimickit_yt_series_00_intro/
├── MimicKit/          # Cloned original repo
│   ├── ...
│   └── data/
│       ├── agents/
│       ├── assets/
│       ├── datasets/
│       ├── engines/
│       ├── envs/
│       ├── logs/
│       ├── models/
│       └── motions/
└── Dockerfile
```

## 3. Build the Docker Image

From the root folder (`mimickit_yt_series_00_intro`), build the Docker image:

```bash
docker build . -t mimickit_image
```

## 4. Run Training

Once the image is built, start training with:

```bash
docker run -it --rm --gpus all --network host --ipc=host \
    -e DISPLAY="$DISPLAY" \
    -e NVIDIA_DRIVER_CAPABILITIES=all \
    -e __GLX_VENDOR_LIBRARY_NAME=nvidia \
    -e __NV_PRIME_RENDER_OFFLOAD=1 \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v "$(pwd)/MimicKit:/workspace/MimicKit" \
    -w /workspace/MimicKit \
    mimickit_image \
    python mimickit/run.py \
        --mode train \
        --num_envs 4096 \
        --engine_config data/engines/newton_engine.yaml \
        --env_config /workspace/MimicKit/data/envs/deepmimic_humanoid_env.yaml \
        --agent_config data/agents/deepmimic_humanoid_ppo_agent.yaml \
        --visualize false \
        --out_dir /workspace/MimicKit/output/output_spinkick/
```

> **Note:** If you run into an out-of-memory error, lower `--num_envs` (this will slow down training slightly).

## 5. Visualize Training Progress

To check how the training is going and see how well the character has learned to move at the current checkpoint, run:

```bash
xhost +local:docker > /dev/null
docker run -it --rm  --gpus all --network host --ipc=host \
    -e DISPLAY="$DISPLAY" \
    -v "$(pwd)/MimicKit:/workspace/MimicKit" \
    -w /workspace/MimicKit \
    mimickit_image \
    python mimickit/run.py \
        --mode test \
        --num_envs 1 \
        --engine_config data/engines/newton_engine.yaml \
        --env_config /workspace/MimicKit/data/envs/deepmimic_humanoid_env.yaml \
        --agent_config data/agents/deepmimic_humanoid_ppo_agent.yaml \
        --model_file /workspace/MimicKit/output/output_spinkick/model.pt \
        --visualize true
```