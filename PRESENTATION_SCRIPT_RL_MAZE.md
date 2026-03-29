# Presentation Script: Escape from a Maze Using Reinforcement Learning

Estimated speaking time: 10 to 12 minutes

## 1. Opening (45 to 60 seconds)
Good morning everyone.
Today I am presenting our project, Escape from a Maze using Reinforcement Learning.
The core idea is simple: an agent starts somewhere inside a maze, and it must learn the best sequence of moves to reach the exit while maximizing reward.

This project is not just a demo. It is a full reinforcement learning lab where we compare random behavior, tabular temporal-difference methods, eligibility traces, and Deep Q Networks in the same environment.

## 2. Problem and Motivation (1 minute)
Why does this matter?
Because reinforcement learning is about sequential decision-making under uncertainty, and maze navigation is a clean way to study that.

In our environment, each move has a cost, wrong moves are penalized, and reaching the exit gives a reward.
This creates the same optimization structure we see in larger real-world control tasks.

## 3. MDP Framing (1 to 1.5 minutes)
We formulated this as a Markov Decision Process.

State:
The current grid position of the agent.

Actions:
Move left, right, up, or down.

Transition:
The environment updates position based on valid movement and walls.

Reward:
Plus ten for exit.
Small negative for normal movement.
Higher negative for revisits.
Strong negative for impossible moves.

Terminal conditions:
Win when exit is reached.
Lose when cumulative reward drops below threshold.

This setup teaches the balance between exploration and exploitation.

## 4. What we implemented (2 minutes)
We implemented and compared multiple models:

1. RandomModel
No learning, only random movement. It serves as baseline.

2. QTableModel
Learns Q-values for each state-action pair.

3. SarsaTableModel
On-policy learning. Updates Q using the next action selected by the current policy.

4. QTableTraceModel and SarsaTableTraceModel
These add eligibility traces, so previously visited state-action pairs are also updated with decayed credit.
This improves credit assignment and usually speeds convergence.

5. QReplayNetworkModel
This is Deep Q learning with a neural network and replay memory.
It approximates Q-values instead of storing them directly in a table.

## 5. Nitty-Gritty Technical Details (2 to 2.5 minutes)
Let me explain the technical depth briefly.

For tabular Sarsa, we use the temporal-difference update:
Q of s, a becomes Q of s, a plus alpha times reward plus gamma Q of s-prime, a-prime minus Q of s, a.

For trace methods:
We maintain an eligibility dictionary for recently visited state-action pairs.
At each step we compute TD error delta and update all traced pairs proportionally.
Then each trace decays by gamma times lambda.

For Deep Q:
We maintain replay memory transitions.
At training time, we sample minibatches, create Q-targets, and train with mean squared error.
This is powerful for large spaces but computationally expensive here.

## 6. Visual Outputs and Interpretation (1.5 minutes)
The project generates useful visuals:

1. Maze movement trajectory:
You can see how the path improves over episodes.

2. Best-action map with arrows:
Each cell shows the preferred move direction.
Greener arrows indicate stronger confidence.

3. Training curves:
Win rate and cumulative reward are plotted over episodes.

In our run, Sarsa with eligibility trace converged quickly and produced clean directional policy flow toward the exit.

## 7. Syllabus Mapping (UNIT V) (1 minute)
This project directly covers:
- Reinforcement learning foundations
- Markov process and MDP reasoning
- Optimal policy approximation
- TD learning
- Deep Q and function approximation

Topics not fully implemented but naturally extendable from this code:
- Double DQN
- REINFORCE
- Actor-Critic
- Dynamic programming baselines like value iteration

## 8. Novelty and Contribution (1 minute)
What is novel in our work?

1. Single codebase comparison of random, tabular, trace, and deep models.
2. Real-time visual explainability of learned policy.
3. Practical demonstration that deep models are not always best for small environments.
4. Ready extension point for advanced UNIT V methods.

## 9. Limitations and Future Work (45 to 60 seconds)
Limitations:
- small discrete maze
- simple state representation
- no stochastic transitions

Future work:
- implement Double DQN with target network
- add policy gradient methods like REINFORCE
- add Actor-Critic architecture
- benchmark on larger dynamic mazes

## 10. Closing (30 seconds)
To conclude, this project gives a full end-to-end reinforcement learning workflow, from MDP design to algorithmic training to interpretable visuals.
It is a strong academic and practical base for deep reinforcement learning topics in UNIT V.

Thank you.
