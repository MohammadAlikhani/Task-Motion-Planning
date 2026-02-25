# Developed Environment

The planning environment is a **cluttered kitchen-bar layout** containing several types of obstacles: a long **bar counter** on the left, a central **dining table**, and a series of **chairs and side tables** arranged on the right side. The Tiago robot must navigate through **both open regions** with wide free space and **narrow passages** formed between chairs and furniture. This combination of spacious and tightly constrained areas makes the scenario challenging, requiring planners to balance global exploration with precise local navigation to avoid collisions.

# OMPL Geometric Planners


# 1. Selection of RunCount Parameter

Before defining the main experimental configuration, an initial study was carried out to determine an appropriate value for the **`runCount`** parameter.  
This parameter specifies the number of independent repetitions performed for each planner configuration, allowing the analysis of variability and statistical stability in the results.

To evaluate its effect, several tests were executed with values of **5**, **10**, and **20** runs using both the **RRTConnect** and **PRM** planners.  
This comparison aimed to verify that the conclusions were consistent across different motion-planning algorithms.

With **5 runs**, the distributions appeared highly scattered, and median planning times fluctuated considerably between range values, indicating that the sample size was too small to produce representative trends.  
When using **10 runs**, the boxplots became more compact and consistent, revealing clear patterns while maintaining reasonable computation time.  
Increasing the repetition to **20 runs** meant that variance appeared again in the plot,  exposing more outliers due to the stochastic nature of sampling-based planners.

Consequently, **`runCount = 10`** was selected for all subsequent experiments, as it offers a good compromise between **statistical reliability** and **computational efficiency**, ensuring consistent, interpretable, and reproducible results.

![Effect of runCount on RRTConnect performance](figures/rrt_runCount_comparison.png)  
**Figure 1.** Comparison of RRTConnect planning times for different `runCount` values (5, 10, and 20). Increasing repetitions stabilizes median trends and reduces variability, while excessive runs only increase computation time and highlight random outliers.

![Effect of runCount on PRM performance](figures/prm_runCount_comparison.png)  
**Figure 2.** Comparison of PRM planning times for different `runCount` values (5, 10, and 20). The left plot shows `runCount = 5`, the middle `runCount = 10`, and the right `runCount = 20`. As in RRTConnect, increasing repetitions improves stability, but beyond 10 runs, the overall trends have variance again while computation time grows.


# 2. Analysis of the Range Parameter in RRTConnect

The **`Range`** parameter defines the maximum extension distance between consecutive nodes during tree expansion.  
It directly influences how the RRT planner explores the configuration space: smaller values lead to dense, fine-grained exploration, while larger ones promote faster, but coarser, coverage.

To identify an optimal trade-off between exploration efficiency and computational cost, a parameter sweep was performed with values ranging from **0.1 to 1.0**.  
All experiments were executed in the same environment with identical start–goal configurations.

---

### 2.1 Qualitative Results

The following figure shows the resulting exploration trees and paths for different `Range` values.

![RRTConnect Range Sweep](figures/rrt_range_sweep.png)  
**Figure 3.** RRTConnect performance for different `Range` values.  
- **Range = 0.1:** The tree grows too slowly and fails to connect start and goal.  
- **Range = 0.25–0.5:** Good coverage and successful connection with balanced node density.  
- **Range = 0.8–1.0:** Rapid expansion but sparse sampling near obstacles, leading to longer or less precise paths.

Visually, the planner at `Range = 0.3` achieved stable connections with an efficient, well-shaped trajectory and without redundant exploration.

---

### 2.2 Quantitative Results

To support the visual findings, quantitative comparisons were made based on **planning time**, **collision checks**, and **memory usage**.

#### (a) Planning Time

![RRTConnect Range vs Time](figures/rrt_range_time.png)  
**Figure 4.** Planning time across different `Range` values.  
The computation time decreases as the range increases, up to 0.3–0.5, after which performance stabilizes.  
`Range = 0.3` offers the **lowest average time** with consistent results across all runs.

#### (b) Collision Checks

![RRTConnect Range vs Collision Checks](figures/rrt_range_collision.png)  
**Figure 5.** Collision checks for each `Range`.  

Range = 0.1 produced very small local expansions and often failed to connect start and goal, so it is not meaningful for comparison.

Range = 0.3 achieved the lowest number of collision checks, as the planner progressed with short but efficient steps.

When increasing the range to 0.5, 0.8 and 1.0, the number of collision checks increased consistently. This happens because longer extension steps require more fine-grained validation along each segment and generate more attempted motions that approach obstacles.

Therefore, larger ranges are more computationally expensive, while 0.3 offers the best balance between efficient progress and low collision-checking cost.
#### (c) Memory Usage

![RRTConnect Range vs Memory](figures/rrt_range_memory.png)  
**Figure 6.** Memory usage versus `Range`.  
Memory consumption grows with range due to longer connection attempts, but the **minimum memory footprint** occurs around `Range = 0.3`, confirming it as an efficient configuration.

---

### 2.3 Discussion

`Range = 0.1` was discarded due to failure to reach the goal within the allowed planning time.  
Among the successful configurations, **`Range = 0.3`** clearly stands out as the most efficient option — it achieved **the lowest time, lowest memory use, and fewest collision checks** while maintaining full success across all trials.  
This indicates a good balance between exploration and convergence, avoiding both over-refinement (small range) and overshooting (large range).

Higher values like 0.8 and 1.0 provided faster initial exploration but led to less controlled paths and occasional instability in cluttered regions.  
Therefore, **`Range = 0.3`** was selected as the optimal configuration for the rest of the experiments, as it ensures both **computational efficiency** and **trajectory reliability**.


# 3. Comparison between RRT Planners

In this section, we compare the behavior and performance of three different sampling-based motion planners within the **Tiago robot environment**: **RRTConnect**, **LazyRRT**, and **RRTStar**. All planners used the previously optimized Range = 0.3 parameter ensuring fair comparison
The objective is to evaluate how each planner explores the configuration space and constructs a valid motion path under the same conditions:  

- **Max Planning Time:** 20 seconds  
- **Range:** 0.3  
- **Speed Factor:** 10  
- **Solution Simplification:** Level 2  
- **Repetitions (runCount):** 10  

---

### 3.1 Qualitative Comparison

The images below show the exploration trees (blue) and resulting paths (red) generated by each planner in Kautham.


![RRT Planners – Planning Time All](figures/rrt_all.png)  
**Figure 7.** Comparison between RRT planners in the same environment with identical parameters.  
From left to right: **RRTConnect**, **LazyRRT**, and **RRTStar**.


At first observation:
- **RRTConnect** produces a fast and direct path with a relatively sparse exploration tree, indicating efficient convergence and focused growth toward the goal.
- **LazyRRT** displays a denser sampling pattern since it postpones collision checks until after a tentative path is found, resulting in wider exploration before validation.
- **RRTStar** generates the densest and most uniformly distributed samples due to its rewiring mechanism, which iteratively improves path optimality rather than minimizing planning time.

This setup enables a balanced visual and quantitative comparison of each planner’s performance, highlighting trade-offs between **speed**, **consistency**, and **path optimality**.  
Subsequent subsections will analyze the **benchmark metrics** (planning time, collision checks, valid segment fraction, and memory usage) to provide a complete evaluation.



## 3.2 Quantitative Results

The benchmark was executed using identical parameters for the three planners (**maxTime = 20 s**, **Range = 0.3**, **Simplify Solution = 2**, **Speed Factor = 10**, **runCount = 10**).  
The goal was to assess their performance under the same computational and environmental conditions, focusing on **planning time**, **valid segment fraction**, **collision checks**, and **success rate**.

---

### (a) Planning Time

![RRT Planners – Planning Time](figures/rrt_all_time.png)  
**Figure 8.** Planning time comparison between RRTConnect, LazyRRT, and RRTStar.

- **RRTConnect** achieved the fastest results, with a median around **5 seconds** and low variability across runs.  
  Its **bidirectional tree expansion** rapidly connects the start and goal, providing high consistency and robustness.  
- **LazyRRT** showed **higher and more variable times** (≈10–20 s), due to its deferred validation: when invalid segments are detected late, recomputation increases total time.  
- **RRTStar** was consistently the **slowest**, always reaching the **20 s time limit**, since it continues to **rewire and optimize** until time expires.

---

### (b) Collision Checks

![RRT Planners – Collision Checks](figures/rrt_all_collisions.png)  
**Figure 9.** Number of collision checks performed by each planner.

- **RRTStar** performed the **highest number of collision checks** (≈75,000–80,000), reflecting its continuous optimization and node rewiring.  
- **RRTConnect** required a **moderate amount** (≈30,000–45,000), achieving a balance between efficiency and path completeness.  
- **LazyRRT** performed the **fewest checks**, as it postpones collision validation until a full candidate path is generated.  
  The larger variability in LazyRRT’s results aligns with its inconsistent runtimes and occasional failures.

---

### (c) Valid Segment Fraction

![RRT Planners – Valid Segment Fraction](figures/rrt_all_validsegment.png)  
**Figure 10.** Fraction of valid (collision-free) segments in the final trajectory.

- **LazyRRT** achieved the **highest median valid segment fraction (~0.6)**, thanks to its post-hoc validation approach that filters invalid segments after a path is found.  
- **RRTStar** reached **intermediate values (~0.45)**, consistent with its optimization-driven rewiring.  
- **RRTConnect** exhibited the **lowest fraction (~0.3)**, reflecting its prioritization of speed over local refinement.

However, it is important to note that **LazyRRT failed in 3 out of 10 runs**, highlighting its **instability and sensitivity** to environment complexity.  
Both **RRTConnect** and **RRTStar** successfully solved **10 out of 10 runs**, confirming their robustness.

---

### (d) Discussion and Summary

- **RRTConnect** stands out as the **fastest and most consistent** planner, reliably finding feasible paths in all runs with minimal computation.  
- **LazyRRT** can achieve high-quality paths when successful, but its **inconsistent performance** and partial failures limit its reliability.  
- **RRTStar** is **computationally intensive** but provides the **shortest, smoothest, and most optimized paths**, validating its focus on asymptotic optimality.

Overall, these results confirm the expected theoretical trade-offs:  
- **RRTConnect →** Efficiency and robustness.  
- **LazyRRT →** Potentially higher validity but inconsistent.  
- **RRTStar →** Optimality at the cost of computation time.


---

### (e) Solution Length and Path Optimality

![RRT Planners – Solution Length](figures/rrt_all_length.png)  
**Figure 11.** Solution length comparison between RRTConnect, LazyRRT, and RRTStar.  
RRTStar consistently produces the shortest and most optimized paths, confirming its rewiring-based optimality.

As expected, the **solution length** results are consistent with the theoretical properties of each planner.  
**RRTStar** achieved the **shortest trajectories**, demonstrating its asymptotic optimality through continuous cost-based rewiring and refinement.  
**RRTConnect** obtained **intermediate-length paths**, offering a balance between computational efficiency and trajectory quality, while **LazyRRT** produced the **longest paths**, as its deferred validation strategy emphasizes feasibility over geometric optimization.

Overall, the observed trend follows the theoretical expectation:  
**RRTStar → shortest path; RRTConnect → medium; LazyRRT → longest.**


# 4. PRM DistanceThreshold Sweep

In this experiment, we analyzed how varying the **DistanceThreshold** parameter affected the performance of the PRM planner.  
The threshold was swept from **0.05** to **1.2**, while keeping the number of samples and all other parameters fixed.  
This study aimed to understand how connectivity, memory, and computation time evolve as the connection radius changes.

---

### 4.1 Visual Results

The figure below shows the trajectories obtained for each tested value of **DistanceThreshold**.

For **low values** (0.05–0.3), the planner failed to find a valid path because the roadmap was too sparse and the nodes could not connect across open areas.  
At **0.4, 0.6 and 0.8**, the planner finally achieved full connectivity, producing valid trajectories through the scene, though still with high computational effort.  
When increasing the threshold to **1.0 and 1.2**, the roadmap became dense and paths were found quickly and efficiently, with smooth trajectories and fewer failed runs.

![Iterations, Collision Checks and Graph Motions](figures/dist_threshold_iterations.png)

**Figure 12.** PRM DistanceThreshold sweep results (`0.05–1.2`).  
Trajectories obtained for different connection DistanceThreshold. Low thresholds (0.05–0.4) fail to connect due to sparse roadmaps, while larger values (0.8–1.2) produce valid and smooth paths across the environment.

When the threshold exceeded approximately **0.8**, connectivity improved sharply.  
Each node could connect with more neighbors, allowing the graph to become **fully connected** much faster.  
As a result, the number of iterations and collision checks **dropped significantly** beyond this value.

---


### 4.2 Quantitative Analysis

#### **Memory Usage**

Memory consumption increased progressively with the threshold value.  
As each node could connect to more neighbors, the number of stored edges grew rapidly, resulting in **denser and heavier graphs**.  
Although planning became faster at higher thresholds, the **memory cost rose significantly**, reaching its maximum around `DistanceThreshold = 1.2`.

![Memory Usage](figures/dist_threshold_memory.png)

**Figure 13.** Memory usage vs. DistanceThreshold.  
Memory consumption increases steadily with the radius, as more edges are created between samples, resulting in denser and heavier graphs.


#### **Iterations, Collision Checks, and Graph Motions**

For small thresholds (`0.05–0.8`), the roadmap was **under-connected**, so the planner required many iterations and collision checks to attempt linking the start and goal nodes.  
This behavior explains the high computational load observed in this range.  
Once the threshold surpassed **0.8**, the planner achieved full connectivity and the number of checks and iterations **dropped sharply**, since fewer attempts were needed to construct a valid path.

![Iterations, Collision Checks and Graph Motions](figures/dist_threshold_collision.png)

**Figure 14.** Iterations, collision checks, and graph motions vs. DistanceThreshold.  
High values are observed up to `0.8`, when the planner repeatedly attempts to connect disconnected components. Beyond `1.0`, connectivity improves and the number of checks drops sharply.

#### **Planning Time**

Planning time followed the same trend as the last figure (Iterations, Collision Checks, and Graph Motions).  
It was **high** for small and medium thresholds (`0.05–0.8`) because the planner repeatedly tried to connect disconnected components.  
From **1.0 onwards**, the roadmap reached a stable and well-connected state, and **planning time decreased dramatically**, as valid solutions were found in fewer iterations.

---

### 4.3 Discussion

These results reveal a clear **transition zone** between disconnected and fully connected roadmaps:
- For thresholds below `0.8`, the planner struggles with **low connectivity**, resulting in high computation time, numerous collision checks, and frequent failures.
- For thresholds around `1.0–1.2`, connectivity becomes **complete**, planning time drops significantly, and the generated paths are **shorter and smoother**.
- However, this improvement comes with an **increase in memory usage** due to the dense graph structure.

Therefore, the optimal configuration corresponds to the **smallest DistanceThreshold** that ensures complete connectivity and reasonable memory consumption — in this experiment, approximately **`DistanceThreshold = 1.0`**.

---

### 4.4 Summary Table

| Parameter Range | Behavior Summary | Result |
|-----------------|------------------|--------|
| `0.05–0.4` | Sparse graph, failed to connect | No valid path |
| `0.6–0.8` | High iterations and collision checks, valid but inefficient paths | Partial connectivity |
| `1.0–1.2` | Fully connected, smooth trajectories, fast planning | Optimal region |



## 5. Results — PRM MaxNearestNeighbors Sweep

This test explores how varying the **MaxNearestNeighbors** parameter affects the PRM planner’s performance and the resulting trajectories.  
This parameter determines the **maximum number of neighboring nodes** each sample in the roadmap attempts to connect to, influencing **connectivity**, **path quality**, and **computation cost**.  
Values tested: **5, 10, 20, and 30**.

---

### 5.1 Visual Results

The figure below shows the resulting trajectories in the same kitchen environment for different values of `MaxNearestNeighbors`.

![PRM MaxNearestNeighbors Sweep](figures/maxnear.png)

**Figure 15.** PRM results for different `MaxNearestNeighbors` values (5–30).

- **5 neighbors:** The roadmap is sparse, producing a long and less efficient path. Connectivity is limited, especially around narrow passages.  
- **10 neighbors:** Connectivity improves; the path becomes more direct and reliable.  
- **20 neighbors:** The roadmap is well-connected, leading to smooth, optimized paths that naturally avoid obstacles.  
- **30 neighbors:** The roadmap becomes very dense, filling much of the workspace with unnecessary edges. The path quality is more inefficientand with higher computation and memory costs.

---

### 5.2 Quantitative Analysis

#### **Planning Time**

![Planning Time](figures/maxnear_time.png)

**Figure 16.** Planning time vs. `MaxNearestNeighbors`.  

Planning time remains relatively stable across all values, showing only small variations.  
This indicates that the increase in connections does not significantly affect time in this scenario, likely because the environment is moderately cluttered and already well-connected with 10–20 neighbors.

#### **Memory Usage**

![Memory Usage](figures/maxnear_memory.png)

**Figure 17.** Memory usage vs. `MaxNearestNeighbors`.  


Memory consumption increases steadily as the number of neighbors grows.  
Each additional neighbor introduces more edges to the roadmap, resulting in a denser and heavier graph.  
The highest memory usage occurs at 30 neighbors, confirming that dense connectivity comes at a clear storage cost.

#### **Collision Checks**

![Collision Checks](figures/maxnear_collision.png)

**Figure 18.** Collision checks vs. `MaxNearestNeighbors`.  

Collision checks are lowest at 5 neighbors due to the sparse graph (fewer edges to validate).  
They rise for 10–20 neighbors, since the planner must verify more potential connections during roadmap construction.  
At 30 neighbors, the collision checks decrease again, as the roadmap becomes saturated and fewer new valid connections are attempted.

---

### 5.3 Discussion

Theoretical behavior aligns well with these results:
- Increasing `MaxNearestNeighbors` enhances **graph connectivity** and **solution reliability**, especially in environments with obstacles.  
- However, beyond a certain threshold (≈20 neighbors), the **benefits saturate** — paths do not improve significantly, but **memory and connection validation costs** grow.  
- The **slight drop in collision checks** at 30 neighbors suggests that the graph has reached a connectivity limit, where most potential edges are already explored or redundant.

Visually, this can be seen in the Kautham snapshots:  
at 5 neighbors, the roadmap is incomplete; at 10–20, it becomes stable and efficient; and at 30, the environment is densely covered with edges offering no practical path improvement.

---

### 5.4 Summary Table

| MaxNearestNeighbors | Path Quality | Memory | Collision Checks | Planning Time | Observation |
|----------------------|--------------|---------|------------------|----------------|--------------|
| 5 | Sparse, long path | Low | Low | Medium | Insufficient connectivity |
| 10 | Reliable, smoother | Medium | Moderate | Stable | Balanced performance |
| 20 | Optimal path, good coverage | High | High | Stable | Best overall configuration |
| 30 | Similar path, very dense roadmap | Very High | Slightly lower | Stable | Unnecessary overhead |




## 6. PRM Sampling Strategies

In this section, we compare the effect of different **sampling methods** used by the PRM planner: **Random**, **SDK**, **Halton**, and **Gaussian**.  
Each method determines how samples are distributed in the configuration space, which directly impacts **coverage**, **path smoothness**, and **computation efficiency**.  
All experiments were run under the same conditions and environment.

---

### 6.1 Visual Overview

The figure below shows the resulting trajectories obtained with the four sampling strategies.

![PRM Sampling Overview](figures/prm_sampling.png)  
**Figure 19.** PRM planner results using different sampling strategies: Random, Halton, Gaussian, and SDK (from left to right).  
All planners found valid paths in the same kitchen environment, but with different roadmap densities and path characteristics.

---

### 6.2 Qualitative Analysis

#### Random Sampling:
  Produces an irregular but uniform distribution. It covers the space without bias, but can require more samples to achieve consistent connectivity.  
  The resulting path in this case is feasible but slightly irregular, as shown in the figure below.

![PRM Random Sampling](figures/prm_rnd.png)  
**Figure 20.** PRM using Random sampling in the main kitchen environment. The roadmap covers the space but includes redundant nodes and edges, leading to inefficient exploration.

---

- **Random Test**

To further analyze its behavior, additional tests were performed in two different scenarios:

![PRM Random Narrow and Closed Tests](figures/prm_random_tests.png)  
**Figure 21.** Comparison of PRMRandom in two different environments.  
(a) In a narrow passage, the planner often failed to find a valid path due to insufficient sampling near the tight opening.  
(b) In a closed and cluttered area, it successfully found a path, though it expanded unnecessarily across the entire map.

When testing **PRMRandom** in a **narrow passage**, it often failed to find a valid path, since its uniform random sampling did not generate enough nodes near the tight opening to ensure connectivity.  
However, in a **closed or more cluttered area**, the planner successfully found a solution, although it expanded unnecessarily across the entire map, showing **inefficient exploration and longer computation time**.  

This highlights the **unpredictable behavior** of random sampling — it can solve simple cases efficiently but performs inconsistently in environments requiring precise local coverage.

---
#### SDK Sampling:
  Offers slightly more structured coverage, often improving reproducibility and connection consistency. The path is smoother and shorter than with random sampling.

---


#### Halton Sampling:
  Uses a low-discrepancy sequence that ensures **even coverage** of the space.  
  It provides a dense, well-distributed roadmap with excellent connectivity and typically **the shortest and smoothest path** among uniform-based samplers.

---


#### Gaussian Sampling:

Concentrates samples around obstacle borders, improving exploration near narrow passages but leaving open areas under-sampled.  
  In this scene, the planner still found a valid path, but with a more complex and longer trajectory than Halton or SDK.

![PRM Gaussian Sampling](figures/prm_gaussian.png)  
**Figure 22.** PRM using Gaussian sampling in the main kitchen environment. Samples cluster near obstacles, forming a valid but less efficient path.

---

#### Gaussian Test

To further analyze the behavior of the Gaussian sampler, an additional test was carried out in an open environment.

![PRM Gaussian Open vs Halton](figures/prm_gaussian_test.png)  
**Figure 23.** PRMGaussian in an open environment.  
**PRMGaussian** failed to find a valid path, since its sampling focuses near obstacle boundaries and produces too few useful samples when the space is largely open.  

In open environments, **PRMGaussian** often failed to find a valid path, as its boundary-biased sampling led to sparse coverage of free space.  
This confirms that the **Gaussian strategy** is better suited for **cluttered scenes or narrow passages**, where its sampling bias near obstacles becomes advantageous.  
In contrast, **PRMHalton** consistently succeeded in both open and cluttered settings, demonstrating its robust and uniform configuration-space coverage.

---

### 6.3 Discussion

From the visual and qualitative analysis, the following behavior was observed:

- **Halton** achieved the most uniform coverage and produced the shortest, smoothest paths with minimal computational cost.  
- **SDK** delivered similar results, with slightly less uniformity but stable and efficient performance.  
- **Random** showed high variability and required more samples for consistent success.  
- **Gaussian** performed well near obstacles but struggled in open environments due to uneven sample distribution.

These observations suggest that **Halton sampling offers the best trade-off** between uniform coverage, path quality, and computational efficiency, making it the most robust choice for general motion-planning scenarios.

---

### 6.4 Summary Table

| Sampler | Distribution | Coverage | Path Quality | Strengths | Weaknesses |
|----------|--------------|-----------|---------------|------------|-------------|
| Random | Unstructured | Variable | Moderate | Simple, fast in open spaces | Unreliable in narrow passages |
| SDK | Semi-structured | Good | Smooth | Consistent results | Slightly less uniform |
| Halton | Uniform, low-discrepancy | Excellent | High | Best balance overall | Slightly higher setup cost |
| Gaussian | Biased near obstacles | Uneven | Variable | Effective in cluttered areas | Fails in open spaces |




## 7. Comparison Between RRTConnect and PRMHalton

To conclude the benchmarking analysis, the two most representative planners from each family were compared under identical conditions.  
Both planners were executed in the same environment with **maxTime = 20 s**, **Range = 0.3**, **Speed Factor = 10**, **Simplify Solution = 2**, and **runCount = 10**.  
This experiment aimed to contrast a **single-query incremental planner** (RRTConnect) with a **multi-query roadmap-based planner** (PRMHalton), evaluating their trade-offs in terms of **planning time, path length, memory consumption, and collision checks**.

![Comparison between RRTConnect and PRMHalton across four metrics](figures/rrtconnect_prmhalton_comparison.png)  

**Figure 24.** Quantitative comparison between RRTConnect and PRMHalton.  

(a) Planning Time — RRTConnect achieved much lower computation time, typically under 5 s, whereas PRMHalton required up to 30 s to complete the roadmap search. 
(b) Solution Length — RRTConnect produced shorter paths, while PRMHalton resulted in longer but smoother trajectories.   
(c) Collision Checks — PRMHalton performed significantly more checks due to its dense global graph construction, while RRTConnect remained more efficient.  
(d) Memory — PRMHalton consumed more memory because of its roadmap storage, while RRTConnect maintained a lighter structure.

---

### Discussion

The results confirm the expected theoretical behavior of both planners.  
**RRTConnect** exhibited excellent **efficiency**, providing feasible and direct paths with **minimal computational cost**.  
Its bidirectional expansion rapidly connected start and goal configurations, maintaining **low memory usage** and **few collision checks**.  
However, the resulting paths were somewhat less smooth compared to PRMHalton’s globally optimized connections.

In contrast, **PRMHalton** delivered **higher-quality and smoother trajectories** thanks to its **uniform Halton sampling**, but at a significant computational cost.  
Its **planning time**, **memory use**, and **collision checks** were all markedly higher, reflecting the overhead of roadmap creation and exhaustive connectivity analysis.  
Once the roadmap was built, however, PRMHalton showed **very stable and repeatable results** across runs, with consistent solution quality.

In practical terms, **RRTConnect** is better suited for **real-time, single-query tasks** (e.g., navigation or manipulation in dynamic scenes), while **PRMHalton** is advantageous for **static environments** where multiple queries can reuse the precomputed roadmap.  
Both planners achieved 100 % success rate in this environment, demonstrating high robustness and complementarity depending on the task context.

---

![Planned trajectories of RRTConnect and PRMHalton in the kitchen environment](figures/rrtconnect_prmhalton_paths.png)  
**Figure 25.** Qualitative comparison of the planned trajectories.  
RRTConnect (left) produces a fast, efficient path with limited exploration, while PRMHalton (right) builds a denser roadmap resulting in a smoother but computationally heavier trajectory.


## 8. Conclusions

Throughout this work, a complete benchmarking study of sampling-based motion planners was carried out in the Tiago environment using Kautham. The process began with a systematic selection of key parameters. First, the **runCount** sweep showed that 10 repetitions offered stable and reliable statistical results without unnecessary computational effort. Next, the **Range** parameter for RRTConnect was tuned, and **Range = 0.3** emerged as the best balance between exploration efficiency, planning time, and success rate.

Once the configuration was fixed, a full comparison of the **RRT planners** was conducted. The results confirmed the expected theoretical behaviour:  
- **RRTConnect** proved to be the **fastest and most consistent** planner.  
- **LazyRRT** showed **high variability and partial failures** due to deferred collision checking.  
- **RRTStar** produced the **shortest and smoothest paths**, but at the cost of maximum computation time and high collision checks.

The study then explored the **PRM family** using different sampling strategies. The experiments revealed clear differences:  
- **PRMHalton** delivered the **most uniform coverage** and the most stable performance, outperforming the Random, SDK, and Gaussian sampling variants.  
- Gaussian was effective near obstacles but unreliable in open spaces, while Random performed inconsistently in narrow passages.

Finally, the two best planners from each family—**RRTConnect** and **PRMHalton**—were compared directly under identical conditions. RRTConnect maintained **very fast planning times**, low memory usage, and reliable performance. PRMHalton, although slower and more memory-demanding, provided **smoother and slightly better-quality paths** thanks to its low-discrepancy sampling.

Overall, the results highlight a consistent trade-off:  
- **RRTConnect** excels in **speed, efficiency, and robustness**, making it ideal for real-time or single-query tasks.  
- **PRMHalton** excels in **path quality and stability**, making it better suited for multi-query scenarios in static environments.

This study demonstrates the importance of parameter tuning and planner selection, as different methods offer complementary strengths depending on the application.


### When Each Planner Is Useful

### RRTConnect
RRTConnect is ideal for **single-shot, fast queries** where the robot only needs to find a path once.  
It expands trees efficiently, giving **very fast planning times**, low memory usage, and reliable performance in cluttered environments.  
This makes it the best choice for tasks such as moving Tiago from the bar area to a specific table, or any point-to-point navigation that is executed once.

### PRMHalton
PRM with Halton sampling is useful for **multi-query problems**, where many paths are needed within the same environment.  
It builds a **global roadmap** that can be reused, providing stable and consistent solutions once the graph is constructed.  
This is well-suited for repetitive tasks. For example, navigating between multiple tables, patrolling the environment, or performing delivery tasks where the same scene is used repeatedly.

### Summary
- **RRTConnect → Fast, reactive, and efficient for one-time motions.**  
- **PRM-Halton → Best when many paths must be computed in the same map.**



## 9. Future Work — Manipulation Task

For the Final Work, the next step will be to apply the results of this benchmarking study to a **manipulation scenario** using the Tiago robot.  
A proposed task involves enabling the robot to **pick an object—such as a mug—from a table and place it onto a nearby shelf or a table** inside the bar environment.

This manipulation pipeline would include:
- **Base navigation** to approach the table using the selected motion planner (RRTConnect for real-time efficiency).  
- **Arm motion planning** to reach the object while avoiding collisions with the table and surrounding geometry.  
- **Grasp planning**, potentially using predefined grasp poses or a simple heuristic for cylindrical objects.  
- **Lift–transport–place sequence**, where the robot moves the object to the target location while maintaining a safe trajectory.  

The environment used for benchmarking will serve directly as the workspace for the manipulation task, allowing the selected planner to guide both base and arm movements.  
PRMHalton could also be integrated as an offline roadmap for repeated arm-reach queries, such as grasping multiple objects or performing several pick-and-place actions.

This manipulation task will demonstrate the practical applicability of the chosen planners, integrating motion planning, perception assumptions, and real robotic interaction in a coherent final scenario.
