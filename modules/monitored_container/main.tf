variable "wazuh_ip"{
  type = string
}

resource "docker_container" "monitored_container" {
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

output "monitored_container" {
  value = docker_container.monitored_container
}
