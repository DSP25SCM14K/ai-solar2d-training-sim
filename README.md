# AI Solar2D Training Sim

Solar2D / Corona SDK starter project for generating 2D navigation data for AI training.

## What It Does

- Simulates multiple colored agents moving toward goals.
- Adds obstacle penalties and shaped rewards.
- Writes JSONL-like observations to the Documents directory.
- Provides a touch interaction to spawn more obstacles while the simulation runs.

## Run

1. Install Solar2D.
2. Open this folder in the Solar2D Simulator.
3. Run `main.lua`.
4. The simulation writes `solar2d_ai_observations.jsonl`.

## AI Training Use

This project is useful for collecting simple state/reward traces, testing curriculum changes, and producing mobile-friendly synthetic data before porting ideas into a heavier engine.

