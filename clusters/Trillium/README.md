# Trillium
Docs: [Trillium](https://docs.alliancecan.ca/wiki/Trillium) and [Trillium Quickstart](https://docs.alliancecan.ca/wiki/Trillium_Quickstart).

Trillium is split in two Slurm clusters, CPU and GPU. GPU jobs can only be submitted from the GPU login node
```bash
ssh trillium-gpu.alliancecan.ca   # from outside
ssh trig-login01                  # from a CPU login node (tri-login01..06)
```

> **Note:** `trillium.alliancecan.ca` lands on a CPU login node (`tri-login0X`). Submitting a GPU job with `sbatch` from there fails with
> ```
> SBATCH ERROR:
>  GPU resources requested from a CPU login node; please submit from
>  trig-login01.
> ```
> The CPU login nodes can't see the GPU queue either, so `squeue`, `scancel` and `srun --jobid=<jobid>` for GPU jobs also have to be run from `trig-login01`.

## GPU login node
`trig-login01` has 4 H100 (80GB), shared by everyone logged in, good for short tests without a job. The session has no time limit, but each process is killed after 1h of CPU time (`ulimit -t 5400` raises it to 90 min).

## Things that are different here
- **Submit from `/scratch`**: `$HOME` is read-only on the compute nodes, `sbatch` refuses a job whose output would land there.
- **No `--mem` and no `--gres`**: `sbatch` rejects both. Ask for GPUs with `--gpus-per-node=<type>:<n>`, either `h100:1` (24 cores, 192G) or `h100:4` for a whole node (96 cores, 768G).
- **Walltime**: at most 24h in the default `compute` partition, 1h in `debug`.
- **Modules**: `StdEnv/2023` is not loaded by default, load it before anything else. Loading `python/3.10.13` first leaves you with the system Python 3.11.
- **No internet on the compute nodes**: download models/datasets from the login node first and set the `HF_*_OFFLINE` variables.
- **Account**: `def-davlan`.

## Sleeper job
```bash
cd /scratch/davidguz/Repositories/Compute-Canada/clusters/Trillium
sbatch sleeper.sh
srun --pty --jobid=<jobid> nvidia-smi
```
