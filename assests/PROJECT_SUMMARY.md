# Reinforcement Learning Maze Project: Complete Summary

## 1) Project Goal

This project builds and compares reinforcement learning agents that learn to escape a maze.
The environment is modeled as an MDP (Markov Decision Process), where:

- State = the agent's current cell `(x, y)`
- Action = move left, right, up, or down
- Reward = positive for reaching the exit, negative for inefficient or invalid behavior
- Episode = one full attempt from a start cell to terminal state (win or lose)

The core objective is to learn a policy that reaches the exit quickly and reliably from many starting positions.

## 2) High-Level Flow (Start to Finish)

From start to finish, the project runs in this sequence:

1. Define maze layout (`numpy` grid): free cells and walls.
2. Create `Maze` environment with movement rules and reward system.
3. Choose one learning approach in `main.py` using `Test` enum.
4. Train model over episodes (or load a saved deep model).
5. Visualize progress:
   - Maze traversal path
   - Best move map (policy arrows by cell)
   - Win-rate and cumulative-reward curves
6. Evaluate by playing from selected or all valid start positions.
7. Optionally compare speed/performance across algorithms with histogram plots.

## 3) Project Structure and Responsibilities

- `main.py`
  - Entry point.
  - Defines maze matrix and selects experiment mode (`SHOW_MAZE_ONLY`, `Q_LEARNING`, `SARSA_ELIGIBILITY`, `SPEED_TEST_2`, etc.).
  - Triggers training, plotting, and gameplay.

- `environment/maze.py`
  - Defines full environment dynamics and rendering.
  - Handles legal actions, transitions, rewards, episode status, and evaluation (`check_win_all`).

- `models/abstractmodel.py`
  - Base contract for all models (`q`, `predict`, `train`, `save`, `load`).

- `models/qrandom.py`
  - Baseline random action policy (no learning).

- `models/qtable.py`
  - Off-policy tabular Q-learning.

- `models/sarsa.py`
  - On-policy tabular SARSA.

- `models/qtable_trace.py`
  - Q-learning + eligibility traces (TD-lambda style credit assignment).

- `models/sarsa_trace.py`
  - SARSA + eligibility traces.

- `models/qreplaynetwork.py`
  - Neural Q-approximation with experience replay (Keras/TensorFlow).

- `scripts/md_to_docx.py`
  - Converts markdown report into DOCX for submission/reporting.

- `pyproject.toml`
  - Dependency and Python version management (`>=3.12`).

## 4) Environment and Reward Design

The environment uses shaped rewards to drive efficient behavior:

- `reward_exit = +10.0` for reaching exit
- `penalty_move = -0.05` for normal step
- `penalty_visited = -0.25` for revisiting cells
- `penalty_impossible_move = -0.75` for wall/out-of-bounds attempt

Episodes terminate by:

- `WIN` when exit is reached
- `LOSE` when cumulative reward drops below a minimum threshold (prevents endless wandering)

This reward shaping strongly biases the agent toward short, valid, low-repetition paths.

## 5) Approaches Used (Short Intro for Each)

### 5.1 RandomModel

Pure random action selection. It does not learn and is used as a weak baseline.

### 5.2 QTableModel (Q-learning)

- Learns a dictionary table for `(state, action) -> Q value`.
- Off-policy update uses the greedy estimate of next state (`max_a' Q(s', a')`).
- Epsilon-greedy exploration balances trial moves and exploitation.

### 5.3 SarsaTableModel (SARSA)

- Also tabular, but on-policy.
- Update uses the action that policy actually selects next (`Q(s', a_next)`).
- Typically more conservative than pure Q-learning.

### 5.4 QTableTraceModel (Q-learning + eligibility trace)

- Extends Q-learning by updating not just current pair, but recent state-action history.
- Trace decays each step, so recent decisions receive stronger credit/blame.
- Speeds up learning by propagating temporal-difference signal backward.

### 5.5 SarsaTableTraceModel (SARSA + eligibility trace)

- On-policy version of trace-based learning.
- Usually converges quickly and stably in this maze setup.

### 5.6 QReplayNetworkModel (Deep Q with Replay)

- Replaces table with neural approximation.
- Stores transitions in replay memory and trains on sampled batches.
- Supports saving/loading model architecture and weights.
- More expensive computationally; useful as a deep RL demonstration.

## 6) Visualization: What the Output Plots Mean

### 6.1 Maze Trajectory View

![Maze traversal example](maze.png)

What it represents:

- Black cells are walls (blocked).
- Red square is the start cell.
- Green square is the exit.
- Blue line and points show the actual trajectory taken by the current policy in one episode.

How to read it:

- Long detours and loops indicate weak policy.
- A short path that avoids repeats indicates better learning.

### 6.2 Best-Move (Policy) Map

![Best move map](bestmove.png)

What it represents:

- Each free cell has arrow(s) for preferred action(s) under current Q-values.
- Arrow color encodes confidence/value quality from red (weak) to green (strong).
- The map is a global snapshot of learned policy over entire maze.

How to read it:

- Green, coherent arrows flowing toward exit suggest converged policy.
- Scattered red/brown arrows indicate uncertain or under-trained regions.

### 6.3 Single-Model Training Curves

![Sarsa trace training curves](SarsaTableTraceModel.png)

What it represents:

- Top chart: win rate vs episode.
- Bottom chart: cumulative reward vs episode.

How to read it:

- Win rate rising toward `1.0` means robust success across start positions.
- Cumulative reward initially drops during exploration, then recovers as policy improves.

### 6.4 Cross-Model Timing and Episode Histograms

![Model comparison timing and training episodes](timing.png)

What it represents:

- Top row histograms: distribution of episodes required for convergence/training across runs.
- Bottom row histograms: distribution of training times (seconds) across runs.
- Each column is one model.

How to read it:

- Left-shifted episode histogram generally means faster learning.
- Lower-second histogram indicates faster runtime.
- Deep replay model usually has higher runtime cost than tabular methods on this small maze.

## 7) Training Pipeline Details

All trainable models share this pattern:

1. Initialize model state (`Q` table or neural network).
2. Loop over episodes.
3. Choose start cell from all valid empty cells (coverage optimization).
4. Reset environment and simulate steps until terminal status.
5. Update model using reward + next-state estimate (method-specific rule).
6. Optionally render Q policy map during training.
7. Periodically run `check_win_all` to measure convergence across all starts.
8. Decay exploration rate over time.
9. Stop at convergence or max episode budget.

This gives both learning history and convergence diagnostics.

## 8) Evaluation Strategy

The project evaluates quality in multiple ways:

- Qualitative path quality by rendering trajectories.
- Global policy quality with best-move arrows.
- Quantitative learning curves (win rate, cumulative reward).
- Robustness check (`check_win_all`) from all valid starting cells.
- Multi-run distribution comparison with timing/episode histograms.

This combination avoids relying on a single metric and gives stronger confidence in conclusions.

## 9) Key Takeaways

- Tabular RL is very effective for small discrete mazes.
- Eligibility traces improve credit assignment and often speed convergence.
- SARSA variants can be more stable due to on-policy updates.
- Deep replay network works, but is often overkill for low-dimensional, finite-state mazes.
- Visual diagnostics are a major strength of this codebase and make behavior easy to interpret.

## 10) How to Run and Explore

Typical workflow:

1. Set desired experiment in `main.py` via `test = Test.<MODE>`.
2. Run program.
3. Observe trajectory and/or policy visualizations.
4. Inspect win-rate and reward plots after training.
5. Use speed-test modes for algorithm comparison.

Dependencies include `numpy`, `matplotlib`, and optionally `tensorflow/keras` for deep Q mode.

## 11) End-to-End Summary

In one sentence: this project is a complete RL learning lab that starts with a configurable maze environment, trains multiple temporal-difference agents (tabular and deep), visualizes policy and behavior during learning, and compares convergence speed and compute cost across approaches.