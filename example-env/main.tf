## Provider Config
##################
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

provider "docker" {}

## Wazuh Cluster
################
module "local_wazuh" {
  source = "../modules/local-wazuh"
}

output "host_private_ip" {
  value = module.local_wazuh.host_private_ip
}

output "wazuh-cluster" {
  value = module.local_wazuh.wazuh-cluster
}

## Monitored container
######################
module "monitored_container" {
  source = "../modules/monitored_container"
  wazuh_ip = module.local_wazuh.host_private_ip

  depends_on = [module.local_wazuh]
}

output "monitored_container" {
  value = module.monitored_container.this
}

output "monitored_container_ip" {
  value = module.monitored_container.monitored_container_ip
}

## Metasploit container
######################
module "metasploit_container" {
  source = "../modules/metasploit_container"
  target_ip = module.monitored_container.monitored_container_ip

  depends_on = [module.monitored_container]
}

output "metasploit_container" {
  value = module.metasploit_container.this
}

