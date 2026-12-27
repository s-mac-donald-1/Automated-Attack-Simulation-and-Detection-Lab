variable "wazuh_ip"{
  type = string
}

resource "docker_container" "this" {
  image = "ubuntu:24.04"
  name  = "monitored_container"
  network_mode = "bridge"
  rm = true
  command = ["./start.sh"]
  stdin_open = true
  upload {
    content = templatefile("${path.module}/scripts/wazuh-agent-entrypoint.sh.tpl",
    { wazuh_server = var.wazuh_ip })
    file       = "/start.sh"
    executable = true
  }
}

output "this" {
  value = docker_container.this
}
output "monitored_container_ip" {
  value = docker_container.this.network_data[0].ip_address
}