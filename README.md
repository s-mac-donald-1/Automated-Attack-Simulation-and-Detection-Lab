# Automated-Attack-Simulation-and-Detection-Lab


A simple and extensible lab for testing exploits, detections and defensive configurations. Designed to be 

## Requirements
- Requires terraform, docker,docker-compose, python, and internet connection for application installations 

## Usage
Run with terraform from the example-env/ directory or source the modules remotely. See nested READMEs for more info.

## How It Works
When used together, the modules create the following with docker:
- A Wazuh cluster for security monitoring - provisioned based on vendor provided docker compose resources - in its own network with exposed ports.
- A container running a monitoring agent registered to the Wazuh cluster, deployed on the bridge network.
- A container running metasploit, and an ssh_bruteforce attack deployed on the bridge network.
- In the example-env configuration, the metasploit attack triggers the wazuh agent to block authentiction attempts, based on policy stored in the cluster.

