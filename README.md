# 🧠 GA-Optimised Intelligent Smart Home Energy Management System

*A MATLAB-Based Intelligent HVAC and Lighting Control Framework using Fuzzy Logic and Genetic Algorithms*

---

# 📌 Project Overview

This project presents the development of an intelligent smart home energy management system using a Mamdani Fuzzy Logic Controller (FLC) optimised through a Genetic Algorithm (GA).

The system simulates an assistive smart home environment capable of automatically controlling HVAC intensity and window blind positioning using environmental sensor inputs such as temperature, ambient light, and time of day.

The project demonstrates the integration of:

- Fuzzy Logic Control
- Evolutionary Optimisation
- Smart Home Automation
- Intelligent Energy Management
- MATLAB-Based Simulation

The optimisation process improves controller performance by automatically tuning fuzzy membership function parameters to minimise prediction error and enhance energy-efficient behaviour.

---

# 🚀 Key Features

## ✅ Part 1 — Fuzzy Logic Controller Design

- Mamdani-type Fuzzy Inference System
- Multi-input intelligent decision architecture
- HVAC and blind control outputs
- Triangular membership functions
- Expert-rule-based reasoning
- Control surface visualisation

---

## ✅ Part 2 — Genetic Algorithm Optimisation

- Chromosome encoding of membership function parameters
- Population-based optimisation
- RMSE fitness minimisation
- Selection, crossover, and mutation operations
- Convergence analysis
- Automated fuzzy parameter tuning

---

## ✅ Part 3 — Performance Evaluation

- MATLAB simulation analysis
- Original FLC vs GA-optimised FLC comparison
- Fitness convergence visualisation
- Error reduction analysis
- Intelligent control surface comparison
- Energy efficiency interpretation

---

# 🛠 Technologies Used

| Technology | Purpose |
|---|---|
| MATLAB | Main development environment |
| Fuzzy Logic Toolbox | Fuzzy controller design |
| Global Optimization Toolbox | Genetic Algorithm optimisation |
| IEEE LaTeX | Academic paper formatting |
| GitHub | Version control and project hosting |

---

# 📂 Project Structure

```bash
smart-home-fuzzy-ga/
│
├── main_flc.m
├── ga_optimisation.m
├── generate_dataset.m
├── smart_home_controller.fis
├── README.md
│
├── figures/
│   ├── fig_temperature_mf.png
│   ├── fig_light_mf.png
│   ├── fig_time_mf.png
│   ├── fig_hvac_output_mf.png
│   ├── fig_blind_output_mf.png
│   ├── fig_rule_viewer.png
│   ├── fig_ga_chromosome.png
│   ├── fig_ga_evolution.png
│   ├── fig_fitness_curve.png
│   ├── fig_control_surface_flc.png
│   └── fig_control_surface_ga.png
│
├── paper/
│   ├── part_a.tex
│   ├── part_b.tex
│   ├── part_c.tex
│   └── references.bib
│
└── results/
    ├── optimisation_results.csv
    ├── ga_parameters.mat
    └── performance_metrics.txt
