# IBM Infrastructure Management Embedded Terraform Variables
# OpenShift Connection Variables
variable "openshift_api_url" {
  description = "OpenShift API server URL (leave empty for in-cluster config)"
  type        = string
  default     = ""
}

variable "openshift_token" {
  description = "OpenShift OAuth token (get with: oc whoami -t)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "openshift_insecure" {
  description = "Skip TLS verification (use for self-signed certificates)"
  type        = bool
  default     = false
}

# VM Configuration
variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
  default     = "small-vm"
}

variable "vm_description" {
  description = "Description of the virtual machine"
  type        = string
  default     = "Small VM with 1 CPU and 1GB memory"
}

variable "namespace" {
  description = "OpenShift namespace for the VM"
  type        = string
  default     = "default"
}

variable "cpu_cores" {
  description = "Number of CPU cores"
  type        = number
  default     = 1
}

variable "memory_mb" {
  description = "Memory in MB"
  type        = number
  default     = 1024
}

# Cloud-init Configuration
variable "vm_user" {
  description = "Default user for the VM (e.g., centos, fedora, cloud-user)"
  type        = string
  default     = "centos"
}

variable "vm_password" {
  description = "Password for the VM user"
  type        = string
  default     = "changeme123"
  sensitive   = true
}

variable "vm_ssh_key" {
  description = "SSH public key for the VM user (optional)"
  type        = string
  default     = ""
}

# Storage Configuration
variable "disk_size_gb" {
  description = "Disk size in GB"
  type        = number
  default     = 10
}

variable "storage_class" {
  description = "Storage class for the VM disk"
  type        = string
  default     = "ocs-storagecluster-ceph-rbd-virtualization"
}

# Network Configuration
variable "network_name" {
  description = "Network name for the VM"
  type        = string
  default     = "default"
}

# OS Image Configuration - DataSource
variable "datasource_name" {
  description = "Name of the DataSource in openshift-virtualization-os-images namespace"
  type        = string
  default     = "centos-stream9"
}

variable "datasource_namespace" {
  description = "Namespace where DataSource is located"
  type        = string
  default     = "openshift-virtualization-os-images"
}

# Container Image Configuration (kept for backward compatibility)
variable "container_image" {
  description = "Container disk image for the VM (e.g., quay.io/containerdisks/centos-stream:9)"
  type        = string
  default     = "quay.io/containerdisks/centos-stream:9"
}

# Cloud-init Configuration
variable "cloud_init_user_data" {
  description = "Cloud-init user data for VM initialization"
  type        = string
  default     = ""
}

# Labels and Annotations
variable "vm_labels" {
  description = "Labels to apply to the VM"
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
  }
}

variable "vm_annotations" {
  description = "Annotations to apply to the VM"
  type        = map(string)
  default     = {}
}