resource "terraform_data" "generate_certs" {
  provisioner "local-exec" {
    command     = "docker compose -f generate-indexer-certs.yml run --rm generator"
    working_dir = "${path.module}/"
  }

  # Runs after the Wazuh stack is stopped, since the stack depends on this resource.
  provisioner "local-exec" {
    when        = destroy
    command     = "docker compose -f generate-indexer-certs.yml run --rm --entrypoint sh generator -c 'rm -rf /certificates/*.{pem,key}'"
    working_dir = "${path.module}/"
  }
}

data "external" "host_private_ip" {
  program = ["python3", "${path.module}/scripts/local_priv_ip_discovery.py"]
}

resource "docker_compose" "wazuh-cluster" {
  project_name = "wazuh-cluster"

  config_paths = [
    "${path.module}/docker-compose.yml",
  ]

  depends_on = [terraform_data.generate_certs]
}

output "generate_certs" {
  value = resource.terraform_data.generate_certs
}

output "wazuh-cluster" {
  value = resource.docker_compose.wazuh-cluster
}

output "host_private_ip" {
  description = "Private IPv4 address of the host running Terraform"
  value       = data.external.host_private_ip.result.ip
}
