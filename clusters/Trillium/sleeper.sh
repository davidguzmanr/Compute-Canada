#!/usr/bin/env bash
#SBATCH --job-name=sleeper
#SBATCH --nodes=1
#SBATCH --gpus-per-node=h100:1
#SBATCH --time=0-02:00:00
#SBATCH --account=def-davlan
#SBATCH --output=%x-%j.out
#SBATCH --mail-type=ALL
#SBATCH --mail-user=david.guzman@mila.quebec

##################################################################
# Trillium specifics (see README.md in this folder)
#   - Submit from the GPU login node (trig-login01), from a folder
#     under /scratch: $HOME is read-only on the compute nodes.
#   - No --mem and no --gres: the GPU type goes in --gpus-per-node.
#     Each H100 comes with 24 cores and 192G of RAM. Use
#     --gpus-per-node=h100:4 for a whole node.
#   - Max walltime: 24h (compute partition), 1h (debug partition).
##################################################################

##################################################################
# Activate the environment by loading Python and required packages
##################################################################
# StdEnv is not loaded by default on Trillium and has to come first
module load StdEnv/2023
module load python/3.10.13 scipy-stack/2023b
module load gcc arrow/23.0.1
module load cuda/12.2
module load rust/1.85.0

export HF_HOME=/scratch/davidguz/huggingface
export HF_DATASETS_OFFLINE=1
export HF_HUB_OFFLINE=1
export TRANSFORMERS_OFFLINE=1
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

source /scratch/davidguz/environments/Multilingual-MOS-env/bin/activate

echo "NVCC version:"
nvcc --version
echo "NVIDIA SMI:"
nvidia-smi

START_TIME=$(date +%s)
echo "Job $SLURM_JOB_ID starting on $(hostname) at $(date)"
echo "SLURM_NODELIST: $SLURM_NODELIST"
echo "CUDA_VISIBLE_DEVICES: $CUDA_VISIBLE_DEVICES"

echo "Job Array ID / Job ID: $SLURM_ARRAY_JOB_ID / $SLURM_JOB_ID"
echo $HF_HOME
##################################################################
# Start the main job
##################################################################
sleep 1d

##################################################################
# Print ending datetime and total duration
##################################################################
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))
SECONDS=$((DURATION % 60))
echo "Job $SLURM_JOB_ID finished on $(hostname) at $(date)"
echo "Total duration: ${HOURS}h ${MINUTES}m ${SECONDS}s"
