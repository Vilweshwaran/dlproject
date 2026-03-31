# Reinforcement Learning Maze

Train and compare RL agents that learn to reach the maze exit.

## Quick Start (Recommended)

```bash
git clone https://github.com/RO-HIT17/Reinforcement_Learning_Maze.git
cd RL
chmod +x scripts/setup_and_run.sh
./scripts/setup_and_run.sh
```

What the script does:

- installs Python only if missing
- installs uv only if missing
- creates/syncs environment from pyproject.toml
- shows a terminal menu to pick one of 5 approaches
- updates main.py test mode and runs the app

Approach menu:

1. Q_LEARNING
2. Q_ELIGIBILITY
3. SARSA
4. SARSA_ELIGIBILITY
5. DEEP_Q

## Manual Run

```bash
uv sync
MPLBACKEND=QtAgg uv run main.py
```

To switch approach manually, edit the test line in main.py.

## Output Visuals (Current assests)

Maze path visualization:

![Maze](assests/maze.png)

Best-action map learned by policy:

![Best move](assests/bestmove.png)

Example training curves (win rate and cumulative reward):

![Training curves](assests/SarsaTableTraceModel.png)

Cross-model timing and episode histograms:

![Timing](assests/timing.png)

## Full Report

Detailed explanation is available in:

- assests/PROJECT_SUMMARY.md
