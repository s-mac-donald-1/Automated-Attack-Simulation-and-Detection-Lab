variable "attack"{
  type = string
  default = "ssh_bruteforce"
}

variable "target_ip"{
  type = string
}

resource "docker_container" "this" {
  image = "ubuntu:latest"
  name  = "msf"
  network_mode = "bridge"
  rm = true
  command = ["./start.sh"]
  stdin_open = true
  upload {
    content = templatefile("${path.module}/scripts/msf_start.sh.tpl",
    {target_ip = var.target_ip })
    file = "/start.sh"
    executable = true
  }

  upload {
    source = "${path.module}/scripts/msfinstall.sh"
    file = "/msfinstall.sh"
    executable = true
  }  

    upload {
    content = templatefile("${path.module}/scripts/attacks/${var.attack}.rc.tpl",
    {target_ip = var.target_ip })
    file = "/attack.rc"
    executable = true
  }

}

output "this" {
  value = docker_container.this
}
