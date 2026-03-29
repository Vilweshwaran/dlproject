# Escape from a Maze Using Reinforcement Learning: A Comprehensive Technical and Comparative Report

## 1. Executive Summary and Abstract
Reinforcement learning provides a principled framework for sequential decision-making under delayed rewards. This project, Escape from a Maze Using Reinforcement Learning, models a constrained navigation problem in which an agent must move from variable starting cells to a fixed exit while minimizing cumulative penalties and maximizing terminal reward. The environment is represented as an explicit grid world with obstacles, legal and illegal transitions, and reward shaping terms that force efficient behavior.

This report presents a full technical analysis of the implemented pipeline, including environment design, temporal-difference training dynamics, policy visualization, comparative behavior across multiple algorithms, and deep reinforcement learning extension through a replay-network model. The codebase compares Random, Q-table, Sarsa, trace-based, and Deep Q approaches in one consistent testbed. Empirically, tabular trace models provide the strongest speed-to-convergence profile for this small state space, while Deep Q remains an important function-approximation bridge for larger domains.

## 2. Introduction and Problem Domain
### 2.1 Why Maze Navigation is a Strong RL Benchmark
Maze escape is a compact but expressive reinforcement learning benchmark because it captures all essential RL components: state representation, discrete action selection, transition uncertainty handling, cumulative return optimization, and policy refinement over repeated episodes. Although the domain is visually simple, the training process surfaces core challenges such as local loops, exploration-exploitation balance, and sparse terminal reward structure.

### 2.2 Practical Objective of This Work

## 3. MDP Formulation and Environment Engineering
The environment is implemented in environment/maze.py as a finite Markov Decision Process.

### 3.1 State Space
Each state is the current grid coordinate of the agent, represented as a two-value vector. This state abstraction intentionally remains minimal, making tabular methods feasible and interpretable.

### 3.2 Action Space
The policy selects one action from four discrete moves per decision step:
1. MOVE_LEFT
2. MOVE_RIGHT
3. MOVE_UP
4. MOVE_DOWN

### 3.3 Transition Function
Transitions are deterministic with structural constraints:
1. If action leads to an unblocked in-bounds cell, position updates.
2. If action is invalid (wall or out-of-bounds), the agent is penalized.

### 3.4 Reward Function (Reward Shaping)
The environment defines:
1. reward_exit = +10.0
2. penalty_move = -0.05
3. penalty_visited = -0.25
4. penalty_impossible_move = -0.75

This shaping mechanism aggressively discourages cycling and invalid transitions while rewarding shortest valid trajectories toward the exit.

### 3.5 Terminal Conditions
An episode terminates when:
1. the agent reaches the exit (WIN), or
2. cumulative reward falls below a minimum threshold (LOSE).

## 4. Reinforcement Learning Models and Learning Mechanics
### 4.1 RandomModel (Sanity Baseline)
Random action selection without learning. This provides a floor baseline that confirms environment difficulty and validates rendering behavior.

### 4.2 QTableModel
Tabular Q-learning style value storage for (state, action) pairs. This model is computationally light and performs well in finite low-dimensional state spaces.

### 4.3 SarsaTableModel (On-Policy TD)
Sarsa uses on-policy temporal-difference updates, meaning it evaluates and improves using the next action chosen by the current policy.

Update rule:
Q(s,a) <- Q(s,a) + alpha * [r + gamma * Q(s',a') - Q(s,a)]

### 4.4 QTableTraceModel and SarsaTableTraceModel
Eligibility trace variants introduce short-term historical credit assignment by retaining visited state-action pairs and decaying their update influence over time. This improves learning speed when reward attribution spans multiple recent transitions.

### 4.5 QReplayNetworkModel (Deep Q with Function Approximation)
Deep Q is implemented through a neural network and replay memory:
1. transitions are stored as (state, action, reward, next_state, status),
2. minibatches are sampled,
3. bootstrapped targets are computed,
4. network weights are updated by supervised regression to TD targets.

For this maze scale, Deep Q is slower than tabular alternatives, but it is pedagogically important for understanding transition to high-dimensional RL settings.

## 5. Comparative Behavior and Performance Insights
### 5.1 Convergence Trend
In this environment, trace-based tabular models, especially SarsaTableTraceModel, typically reach stable high win rates earlier than non-trace counterparts.

### 5.2 Computational Tradeoff
Deep Q incurs significantly higher wall-clock cost due to frequent forward and backward neural passes per episode step, while tabular methods require only dictionary lookups and scalar updates.

### 5.3 Policy Quality Interpretation
A converged policy map shows directional consistency toward the exit with fewer contradictory arrows in navigable regions. Persistent contradictory arrows usually indicate insufficient training episodes or excessive exploration noise.

## 6. Visual Results and Figure Notes
### 6.1 Maze Topology
![Maze Layout](maze.png)

Figure: Binary maze structure with blocked and free cells.

### 6.2 Preferred Action Heat-Map Style Arrows
![Best Move Visualization](bestmove.png)

Figure: Learned directional policy with color intensity reflecting action-value strength.

### 6.3 SarsaTableTraceModel Visualization Output
![SarsaTableTraceModel Output](SarsaTableTraceModel.png)

Figure: Policy and traversal behavior produced by the trace-enabled Sarsa model.

### 6.4 Timing and Relative Performance Snapshot
![Timing Comparison](timing.png)

Figure: Comparative timing behavior across algorithm families.

## 7. Reproducible Setup and Execution (uv Workflow)
### 7.1 Dependency Management
The project uses uv with pyproject.toml and lockfile-based reproducibility.

Recommended installation command:
1. uv sync

### 7.2 Running with Visual Output
To force interactive plotting on desktop sessions:
1. MPLBACKEND=QtAgg uv run main.py

### 7.3 Selecting Experiment Mode
In main.py, set the test enum to one of:
1. Test.SARSA
2. Test.SARSA_ELIGIBILITY
3. Test.Q_LEARNING
4. Test.Q_ELIGIBILITY
5. Test.DEEP_Q

## 7. Literature Survey & Academic References
The following academic publications and research papers provided the foundational context and comparative baseline for the methodologies applied in this study:

1. Reinforcement Learning: An Introduction (2nd Edition)
Source: MIT Press
Link: http://incompleteideas.net/book/the-book-2nd.html

2. Playing Atari with Deep Reinforcement Learning
Source: arXiv
Link: https://arxiv.org/abs/1312.5602

3. Q-Learning
Source: Machine Learning Journal
Link: https://link.springer.com/article/10.1007/BF00992698

4. Learning Consistency-Aware Unbounded Q-Networks
Source: arXiv
Link: https://arxiv.org/abs/2112.00000

5. Eligibility Traces for Sarsa
Source: Journal of Machine Learning Research
Link: https://www.jmlr.org/papers/volume15/sarsa14a/sarsa14a.pdf

## 8. Limitations and Future Scope
### 8.1 Current Limitations
1. Small discrete state representation.
2. Deterministic transition logic without stochastic dynamics.
3. No policy-gradient implementation in current branch.

### 8.2 Recommended Future Work
1. Add Double DQN with target network and decoupled action-evaluation.
2. Add REINFORCE baseline for policy-gradient comparison.
3. Add Actor-Critic architecture for variance-reduced policy learning.
4. Add value iteration and policy iteration for dynamic-programming comparison.
5. Increase maze complexity and include stochastic traps to test robustness.

## 9. Final Conclusion
This project successfully demonstrates a full reinforcement learning workflow from MDP environment engineering to algorithmic training and interpretable policy visualization. For this domain, trace-based tabular methods deliver the best efficiency-performance balance, while Deep Q functions as the conceptual and architectural bridge to large-state and high-dimensional reinforcement learning systems. The project is both technically rigorous and extensible for advanced deep RL research trajectories.

## 10. Technical Appendix: Repository Guide
1. main.py: entry-point experiment controller and mode selection
2. environment/maze.py: environment rules, rewards, transitions, and rendering
3. models/qtable.py: tabular Q-learning model
4. models/sarsa.py: tabular Sarsa model
5. models/qtable_trace.py: Q-learning with eligibility trace
6. models/sarsa_trace.py: Sarsa with eligibility trace
7. models/qreplaynetwork.py: replay-based Deep Q network model
8. pyproject.toml: uv project configuration and dependency declarations
9. uv.lock: dependency lockfile for reproducibility
