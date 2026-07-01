output "vm_name" {
  description = "Name of the provisioned VM"
  value       = var.vm_name
}

output "vm_namespace" {
  description = "Namespace where the VM is deployed"
  value       = var.namespace
}

output "vm_configuration" {
  description = "VM configuration details"
  value = {
    name         = var.vm_name
    namespace    = var.namespace
    cpu_cores    = var.cpu_cores
    memory_mb    = var.memory_mb
    disk_size_gb = var.disk_size_gb
    datasource   = var.datasource_name
  }
}

output "vm_access_info" {
  description = "Information for accessing the VM"
  value = {
    namespace   = var.namespace
    vm_name     = var.vm_name
    console_cmd = "virtctl console ${var.vm_name} -n ${var.namespace}"
    vnc_cmd     = "virtctl vnc ${var.vm_name} -n ${var.namespace}"
    ssh_cmd     = "virtctl ssh ${var.vm_name} -n ${var.namespace}"
    oc_get_vm   = "oc get vm ${var.vm_name} -n ${var.namespace}"
    oc_get_vmi  = "oc get vmi ${var.vm_name} -n ${var.namespace}"
  }
}

output "vm_labels" {
  description = "Labels applied to the VM"
  value = merge(
    {
      app        = var.vm_name
      managed-by = "terraform"
    },
    var.vm_labels
  )
}