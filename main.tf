terraform {
  required_providers {
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.19"
    }
  }
}

provider "kubectl" {
  host             = var.openshift_api_url
  token            = var.openshift_token
  insecure         = var.openshift_insecure
  load_config_file = false
}

resource "kubectl_manifest" "vm" {
  yaml_body = yamlencode({
    apiVersion = "kubevirt.io/v1"
    kind       = "VirtualMachine"

    metadata = {
      name      = var.vm_name
      namespace = var.namespace
      labels = merge({
        app        = var.vm_name
        managed-by = "terraform"
      }, var.vm_labels)
      annotations = var.vm_annotations
    }

    spec = {
      runStrategy = "Always"

      dataVolumeTemplates = [{
        metadata = {
          name = "${var.vm_name}-disk"
        }
        spec = {
          sourceRef = {
            kind      = "DataSource"
            name      = var.datasource_name
            namespace = var.datasource_namespace
          }
          storage = {
            storageClassName = var.storage_class
            resources = {
              requests = {
                storage = "${var.disk_size_gb}Gi"
              }
            }
          }
        }
      }]

      template = {
        metadata = {
          labels = {
            "kubevirt.io/vm" = var.vm_name
          }
        }

        spec = {
          domain = {
            resources = {
              requests = {
                memory = "${var.memory_mb}Mi"
                cpu    = tostring(var.cpu_cores)
              }
              limits = {
                memory = "${var.memory_mb}Mi"
                cpu    = tostring(var.cpu_cores)
              }
            }

            devices = {
              disks = [
                {
                  name = "datavolumedisk"
                  disk = { bus = "virtio" }
                },
                {
                  name = "cloudinitdisk"
                  disk = { bus = "virtio" }
                }
              ]

              interfaces = [
                {
                  name       = "default"
                  masquerade = {}
                }
              ]
            }
          }

          networks = [
            {
              name = "default"
              pod  = {}
            }
          ]

          volumes = [
            {
              name = "datavolumedisk"
              dataVolume = {
                name = "${var.vm_name}-disk"
              }
            },
            {
              name = "cloudinitdisk"
              cloudInitNoCloud = {
                userData = join("\n", compact([
                  "#cloud-config",
                  "user: ${var.vm_user}",
                  "password: ${var.vm_password}",
                  "chpasswd: { expire: False }",
                  "ssh_pwauth: True",
                  var.vm_ssh_key != "" ? "ssh_authorized_keys:" : "",
                  var.vm_ssh_key != "" ? "  - ${var.vm_ssh_key}" : "",
                  "runcmd:",
                  "  - sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config",
                  "  - sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config",
                  "  - systemctl restart sshd || systemctl restart ssh"
                ]))
              }
            }
          ]
        }
      }
    }
  })
}