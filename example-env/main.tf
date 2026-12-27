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
}
output "monitored_container" {
  value = module.monitored_container.monitored_container
}

