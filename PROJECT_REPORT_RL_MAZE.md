# Escape from a Maze Using Reinforcement Learning: A Comprehensive Technical and Comparative Report

## 1. Executive Summary and Abstract
Reinforcement learning provides a principled framework for sequential decision-making under delayed rewards. This project, Escape from a Maze Using Reinforcement Learning, models a constrained navigation problem in which an agent must move from variable starting cells to a fixed exit while minimizing cumulative penalties and maximizing terminal reward. The environment is represented as an explicit grid world with obstacles, legal and illegal transitions, and reward shaping terms that force efficient behavior.

This report presents a full technical analysis of the implemented pipeline, including environment design, temporal-difference training dynamics, policy visualization, comparative behavior across multiple algorithms, and deep reinforcement learning extension through a replay-network model. The codebase compares Random, Q-table, Sarsa, trace-based, and Deep Q approaches in one consistent testbed. Empirically, tabular trace models provide the strongest speed-to-convergence profile for this small state space, while Deep Q remains an important function-approximation bridge for larger domains.

## 2. Introduction and Problem Domain
### 2.1 Why Maze Navigation is a Strong RL Benchmark
Maze escape is a compact but expressive reinforcement learning benchmark because it captures all essential RL components: state representation, discrete action selection, transition uncertainty handling, cumulative return optimization, and policy refinement over repeated episodes. Although the domain is visually simple, the training process surfaces core challenges such as local loops, exploration-exploitation balance, and sparse terminal reward structure.

### 2.2 Practical Objective of This Work
The target is not only to solve one maze instance, but to compare algorithm classes under a unified environment and rendering stack. This creates an academically useful and reproducible platform for UNIT V Deep Reinforcement Learning preparation, especially for understanding when low-complexity methods outperform deep models.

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

## 8. UNIT V Syllabus Coverage Matrix
Syllabus provided:
Introduction to Reinforcement Learning, Multi-arm Bandit, Markov Processes, Markov Decision Process, Optimal Policy, Dynamic Programming with MDP, Value and Policy Iteration, Deep Q Networks, Deep Q Algorithm, Function Approximation, Double DQN, Policy-Based Methods, REINFORCE, Actor-Critic Method.

### 8.1 Directly Implemented
1. Reinforcement learning fundamentals
2. Markov decision process design
3. Optimal policy approximation through learned Q
4. Temporal-difference learning
5. Deep Q and function approximation

### 8.2 Partially Covered or Extendable
1. Multi-arm Bandit (conceptual relevance, not explicit separate module)
2. Dynamic programming baselines (not implemented)
3. Double DQN (not implemented)
4. REINFORCE (not implemented)
5. Actor-Critic (not implemented)

## 9. Novelty, Contribution, and Academic Value
Although maze RL is a known benchmark, this implementation offers strong educational novelty through integration depth:
1. End-to-end comparison of random, tabular, trace, and deep RL models in one executable pipeline.
2. Transparent policy visualization that supports interpretability during training and evaluation.
3. Practical demonstration of algorithm-selection principle: model complexity must match state-space complexity.
4. Ready extension base for advanced UNIT V methods such as Double DQN and Actor-Critic.

## 10. Limitations and Future Scope
### 10.1 Current Limitations
1. Small discrete state representation.
2. Deterministic transition logic without stochastic dynamics.
3. No policy-gradient implementation in current branch.

### 10.2 Future Directions
1. Add Double DQN with target network and decoupled action-evaluation.
2. Add REINFORCE baseline for policy-gradient comparison.
3. Add Actor-Critic architecture for variance-reduced policy learning.
4. Add value iteration and policy iteration for dynamic-programming comparison.
5. Increase maze complexity and include stochastic traps to test robustness.

## 11. Final Conclusion
This project successfully demonstrates a full reinforcement learning workflow from MDP environment engineering to algorithmic training and interpretable policy visualization. For this domain, trace-based tabular methods deliver the best efficiency-performance balance, while Deep Q functions as the conceptual and architectural bridge to large-state and high-dimensional reinforcement learning systems. As a UNIT V submission, the project is both technically rigorous and extensible for advanced deep RL research trajectories.

## 12. Technical Appendix: Repository Guide
1. main.py: entry-point experiment controller and mode selection
2. environment/maze.py: environment rules, rewards, transitions, and rendering
3. models/qtable.py: tabular Q-learning model
4. models/sarsa.py: tabular Sarsa model
5. models/qtable_trace.py: Q-learning with eligibility trace
6. models/sarsa_trace.py: Sarsa with eligibility trace
7. models/qreplaynetwork.py: replay-based Deep Q network model
8. pyproject.toml: uv project configuration and dependency declarations
9. uv.lock: dependency lockfile for reproducibility
