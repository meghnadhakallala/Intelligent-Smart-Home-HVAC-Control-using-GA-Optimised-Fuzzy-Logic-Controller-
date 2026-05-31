# Intelligent-Smart-Home-HVAC-Control-using-GA-Optimised-Fuzzy-Logic-Controller-
A MATLAB-Based Intelligent Energy Management System for Assistive Smart Home Environments
This project presents the design and optimisation of an intelligent fuzzy logic controller (FLC) for a smart home HVAC and lighting management system using MATLAB and the Fuzzy Logic Toolbox.

The system simulates an assistive smart home environment capable of making adaptive heating, cooling, and lighting decisions based on environmental sensor inputs such as:

Temperature
Ambient Light
Time of Day

To improve controller performance, a Genetic Algorithm (GA) is implemented to automatically optimise fuzzy membership function parameters. The optimisation process minimises prediction error and improves controller smoothness and energy efficiency.

The project combines:

Fuzzy Logic Control
Genetic Algorithms
Smart Home Automation
Intelligent Energy Management
MATLAB Simulation & Visualisation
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
