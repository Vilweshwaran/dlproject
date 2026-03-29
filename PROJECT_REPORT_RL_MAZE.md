# Escape from a Maze Using Reinforcement Learning

## Comprehensive Technical Report

## 1. Executive Summary
This project studies how an intelligent agent learns to escape a grid maze with walls and one exit by interacting with the environment and collecting rewards and penalties. The implementation compares multiple reinforcement learning families, from tabular temporal-difference methods to a neural Deep Q Network (DQN) with replay memory. 

The core finding is practical and important: for this small state space, tabular methods such as Sarsa with eligibility trace converge faster and more reliably than deep models, while DQN provides a bridge to larger and more complex state spaces.

This report explains theory, implementation, algorithmic details, visuals, and syllabus-level mapping to UNIT V (Deep Reinforcement Learning).

## 2. Problem Statement and Objective
### 2.1 Problem
Given a maze represented as a 2D grid:
- 0 means free cell
- 1 means blocked cell (wall)
- one exit cell is defined
- the agent starts in different legal positions

The agent must maximize long-term return while reaching the exit quickly.

### 2.2 Objective
1. Model the maze as an MDP.
2. Train policies with Q-learning and Sarsa variants.
3. Compare trace-based and non-trace tabular methods.
4. Train a DQN model and compare practicality.
5. Visualize movement, policy arrows, and reward/win-rate trends.

## 3. Syllabus Mapping (UNIT V)
Syllabus topics provided:
- Introduction to Reinforcement Learning
- Multi-arm Bandit
- Markov Processes
- Markov Decision Process
- Optimal Policy
- Dynamic Programming with MDP
- Value Iteration and Policy Iteration
- Deep Q Networks
- Deep Q Algorithm
- Function Approximation
- Double DQN
- Policy-Based Methods
- REINFORCE
- Actor-Critic Method

### 3.1 What is directly implemented in this project
1. Introduction to RL: yes
2. Markov Process and MDP: yes
3. Optimal policy (greedy action from learned Q): yes
4. TD learning with bootstrapping: yes
5. Q-learning and Sarsa (on-policy/off-policy family): yes
6. Eligibility trace methods: yes (TD-lambda style idea)
7. Deep Q Network and function approximation: yes

### 3.2 What is conceptually related but not implemented
1. Multi-arm Bandit (single-state exploration setting): not explicitly coded
2. Dynamic Programming with exact model (value/policy iteration): not coded
3. Double DQN: not coded
4. REINFORCE and Actor-Critic: not coded

### 3.3 How this project helps UNIT V preparation
This codebase is a strong foundation for UNIT V because it already contains:
- formal MDP environment design
- practical TD updates
- exploration-exploitation control
- transition from tables to neural approximation

It can be extended into Double DQN and Actor-Critic with minimal architectural disruption.

## 4. Environment Design (MDP Formulation)
The maze environment is implemented in environment/maze.py.

### 4.1 State
State is the current agent position (x, y).

### 4.2 Action Space
Four actions:
- MOVE_LEFT
- MOVE_RIGHT
- MOVE_UP
- MOVE_DOWN

### 4.3 Transition Dynamics
The environment checks legal movement (walls and bounds). Illegal moves keep the agent in effect non-progressive and apply a strong penalty.

### 4.4 Reward Function
- reward_exit = +10.0
- penalty_move = -0.05
- penalty_visited = -0.25
- penalty_impossible_move = -0.75

This reward shaping is crucial:
- positive terminal reward drives goal completion
- mild step penalty encourages short paths
- revisit penalty discourages loops
- illegal move penalty discourages useless actions

### 4.5 Episode Termination
Episode ends when:
1. agent reaches exit (WIN), or
2. accumulated reward drops below threshold (LOSE)

## 5. Model Portfolio and Learning Logic
Models are in models/.

### 5.1 RandomModel
- random action selection
- no learning
- serves as baseline sanity check

### 5.2 QTableModel
- tabular Q-learning style update
- stores Q(state, action) in dictionary/table
- fast and effective for small state spaces

### 5.3 SarsaTableModel
On-policy TD update:
Q(s,a) <- Q(s,a) + alpha * [r + gamma * Q(s',a') - Q(s,a)]

Key property:
- updates using the action actually selected by current policy
- often more conservative than pure greedy off-policy updates

### 5.4 QTableTraceModel and SarsaTableTraceModel
- maintain eligibility traces for visited state-action pairs
- recent states receive stronger updates
- earlier states receive decayed updates

Practical result in this project:
- trace models usually converge in fewer episodes

### 5.5 QReplayNetworkModel (Deep Q)
- neural network approximation of Q(s,a)
- replay memory stores transitions
- sampled minibatches train the network
- saves model architecture and weights for later loading

This is conceptually powerful for large problems but computationally heavy for this small maze.

## 6. Project Execution Pipeline
Entry point is main.py.

Flow:
1. select test mode via enum Test
2. create maze numpy array
3. initialize Maze environment
4. train selected model
5. render policy and movement
6. plot win-rate and cumulative reward curves

## 7. Visual Outputs
### 7.1 Maze layout
![Maze Layout](maze.png)

### 7.2 Learned best action map
![Best Move Visualization](bestmove.png)

### 7.3 SarsaTableTraceModel policy visualization
![SarsaTableTraceModel Output](SarsaTableTraceModel.png)

### 7.4 Timing comparison image
![Timing Comparison](timing.png)

Interpretation guidance:
- greener arrows indicate stronger preferred actions
- coherent directional flow toward exit indicates policy convergence
- detours and conflicting arrows indicate under-training or exploration noise

## 8. Setup and Run (uv based)
The project is configured with uv and pyproject.toml.

### 8.1 Install dependencies
- uv sync

### 8.2 Run with visuals (desktop session)
- MPLBACKEND=QtAgg uv run main.py

### 8.3 Mode selection
Edit test variable in main.py to one of:
- Test.SARSA
- Test.SARSA_ELIGIBILITY
- Test.Q_LEARNING
- Test.Q_ELIGIBILITY
- Test.DEEP_Q

## 9. Experimental Insights
Observed behavior in this project environment:
1. Sarsa eligibility trace converges quickly and stably.
2. Basic tabular methods outperform deep method in wall-clock time.
3. DQN produces high overhead and long runs due to repeated network updates.
4. Reward shaping strongly controls policy quality.

## 10. Novelty and Technical Value
Even though maze RL is a classic setup, this project has practical novelty in educational engineering terms:
1. Unified side-by-side benchmark of random, tabular, trace, and deep methods in one codebase.
2. Real-time visualization of policy quality and movement trajectories.
3. Practical illustration of when deep learning is unnecessary overhead.
4. Direct bridge from textbook MDP/TD concepts to executable systems.
5. Good baseline platform to implement Double DQN and Actor-Critic for academic extension.

## 11. Limitations
1. Small and discrete state space, so deep model is overkill.
2. State representation is low-dimensional position only.
3. No stochastic maze dynamics.
4. No direct implementation of policy gradient family.

## 12. Suggested Extensions (Syllabus-aligned)
1. Double DQN
- add target network and decoupled action selection/evaluation

2. REINFORCE
- parameterize policy pi(a|s) and optimize log-probability gradient

3. Actor-Critic
- actor predicts policy, critic predicts value baseline

4. Dynamic Programming baseline
- implement value iteration for known maze transitions

5. Curriculum learning
- train from easy to hard maze structures

## 13. Conclusion
This project is a clean, reproducible reinforcement learning study that demonstrates MDP modeling, TD updates, policy learning, and deep function approximation in one place. It is especially suitable for UNIT V understanding because it connects theory, code, and visualization end-to-end. The most practical takeaway is that model complexity must match environment complexity: tabular trace methods dominate in small discrete mazes, while DQN is an architectural stepping stone for larger-scale domains.

## 14. Appendix: File-Level Guide
- main.py: experiment entry point and mode selection
- environment/maze.py: MDP environment, rewards, rendering, and transitions
- models/qtable.py: tabular Q model
- models/sarsa.py: tabular Sarsa model
- models/qtable_trace.py: Q model with eligibility trace
- models/sarsa_trace.py: Sarsa with eligibility trace
- models/qreplaynetwork.py: DQN-style replay network model
- pyproject.toml: uv project configuration and dependencies
- uv.lock: reproducible dependency lockfile
