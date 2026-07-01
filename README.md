# IBM Infrastructure Management Embedded Terraform for OpenShift Virtualization

This Terraform configuration provisions a small virtual machine (1 CPU, 1GB RAM) using OpenShift Virtualization through IBM Infrastructure Management's embedded Terraform feature.

## What is Embedded Terraform?

IBM Infrastructure Management includes embedded Terraform that runs directly within the IBM IM platform. This means:
- No need to install Terraform locally
- No provider authentication configuration required
- Terraform runs in the IBM IM context with automatic access to your OpenShift clusters
- Managed through IBM IM's service catalog and automation

## Prerequisites

1. **IBM Infrastructure Management** with:
   - Embedded Terraform enabled
   - OpenShift Virtualization provider configured
   - Access to create VMs in OpenShift

2. **OpenShift Cluster** with:
   - OpenShift Virtualization (KubeVirt) installed
   - Namespace where you want to deploy VMs
   - Appropriate RBAC permissions

## Configuration Files

- `main.tf` - Main Terraform configuration with KubeVirt VM resource
- `variables.tf` - Variable definitions
- `outputs.tf` - Output definitions for VM information
- `terraform.tfvars.example` - Example configuration values

## Setup Instructions

### Step 1: Prepare Your Configuration

In IBM Infrastructure Management, create a new Terraform template or service catalog item with these files.

### Step 2: Configure Variables

Create your `terraform.tfvars` file based on the example:

```hcl
# VM Configuration
vm_name   = "my-small-vm"
namespace = "default"
cpu_cores = 1
memory_mb = 1024

# Container Image
container_image = "quay.io/containerdisks/centos-stream:9"

# Cloud-init
cloud_init_user_data = <<-EOF
#cloud-config
user: admin
password: admin
chpasswd: { expire: False }
EOF
```

### Step 3: Deploy via IBM IM

#### Option A: Service Catalog
1. Navigate to **Services** → **Catalogs** in IBM IM
2. Find your Terraform service catalog item
3. Click **Order**
4. Fill in the required parameters
5. Submit the order

#### Option B: Automation
1. Go to **Automation** → **Embedded Terraform**
2. Create or select your Terraform template
3. Configure variables
4. Execute the template

### Step 4: Monitor Deployment

1. Check the service request status in IBM IM
2. View Terraform execution logs
3. Once complete, the VM will be running in OpenShift

## VM Specifications

The default configuration creates a **small VM** with:

- **CPU**: 1 core
- **Memory**: 1GB (1024 MB)
- **Disk**: Container disk (ephemeral)
- **Image**: CentOS Stream 9
- **Network**: Pod network (masquerade)

## Customization

### Change VM Size

Edit your variables:

```hcl
cpu_cores = 2
memory_mb = 2048
```

### Use Different Image

Choose from available container disk images:

```hcl
# Fedora
container_image = "quay.io/containerdisks/fedora:latest"

# Ubuntu
container_image = "quay.io/containerdisks/ubuntu:22.04"

# CentOS Stream
container_image = "quay.io/containerdisks/centos-stream:9"
```

### Add Persistent Storage

To add persistent storage, modify `main.tf` to include a PVC-backed volume:

```hcl
volume {
  name = "datadisk"
  persistent_volume_claim {
    claim_name = "my-pvc"
  }
}
```

### Custom Cloud-init

Customize the VM initialization:

```hcl
cloud_init_user_data = <<-EOF
#cloud-config
users:
  - name: myuser
    sudo: ALL=(ALL) NOPASSWD:ALL
    ssh_authorized_keys:
      - ssh-rsa YOUR_SSH_KEY_HERE
packages:
  - nginx
  - git
runcmd:
  - systemctl start nginx
EOF
```

## Outputs

After successful provisioning, you'll see:

- **vm_name**: Name of the VM
- **vm_namespace**: Namespace where VM is deployed
- **vm_uid**: Unique identifier
- **vm_configuration**: VM specs (CPU, memory, image)
- **vm_access_info**: Commands to access the VM

## Accessing Your VM

### Via OpenShift CLI (oc)

```bash
# List VMs
oc get vms -n <namespace>

# Get VM details
oc describe vm <vm-name> -n <namespace>

# Check VM status
oc get vmi <vm-name> -n <namespace>
```

### Via virtctl

```bash
# Access console
virtctl console <vm-name> -n <namespace>

# VNC access
virtctl vnc <vm-name> -n <namespace>

# SSH (if configured)
virtctl ssh <vm-name> -n <namespace>
```

### Via OpenShift Web Console

1. Navigate to **Virtualization** → **VirtualMachines**
2. Select your namespace
3. Find your VM and click to view details
4. Use the **Console** tab to access the VM

## Managing the VM

### View Current State

In IBM IM:
1. Go to **Services** → **My Services**
2. Find your VM service
3. View details and Terraform state

### Update VM Configuration

1. Modify your Terraform variables in IBM IM
2. Re-run the Terraform template
3. IBM IM will apply the changes

### Stop/Start VM

```bash
# Stop VM
virtctl stop <vm-name> -n <namespace>

# Start VM
virtctl start <vm-name> -n <namespace>

# Restart VM
virtctl restart <vm-name> -n <namespace>
```

### Destroy the VM

In IBM IM:
1. Navigate to your service
2. Select **Retire** or **Delete**
3. Confirm the action

Or run Terraform destroy through IBM IM's embedded Terraform interface.

## Troubleshooting

### VM Not Starting

Check the VM status:
```bash
oc get vmi <vm-name> -n <namespace>
oc describe vmi <vm-name> -n <namespace>
```

Common issues:
- Insufficient resources in the cluster
- Image pull errors
- Network configuration issues

### Image Pull Errors

Ensure the container image is accessible:
```bash
oc run test --image=<container-image> --rm -it -- /bin/bash
```

### Network Issues

Check pod network configuration:
```bash
oc get network-attachment-definitions -n <namespace>
```

### Check Logs

View VM logs:
```bash
# Get the virt-launcher pod
oc get pods -n <namespace> | grep virt-launcher

# View logs
oc logs <virt-launcher-pod> -n <namespace>
```

## IBM IM Integration

### Service Catalog Integration

Create a service catalog item in IBM IM:
1. **Catalog** → **Catalog Items** → **Add**
2. Select **Terraform Template**
3. Upload your Terraform files
4. Configure dialog elements for variables
5. Set provisioning and retirement workflows

### Automation Integration

Use IBM IM's automation engine:
1. Create Terraform template in **Automation** → **Embedded Terraform**
2. Link to service catalog or run directly
3. Monitor execution in automation logs

### RBAC and Permissions

Ensure users have appropriate permissions:
- View/Order catalog items
- Execute Terraform templates
- Access to target OpenShift namespace

## Best Practices

1. **Use Namespaces**: Deploy VMs in dedicated namespaces for better organization
2. **Resource Limits**: Set appropriate CPU and memory limits
3. **Labels**: Use consistent labeling for tracking and management
4. **Cloud-init**: Always configure cloud-init for proper VM initialization
5. **Monitoring**: Set up monitoring for VM resources and health

## Container Disk Images

Popular container disk images for OpenShift Virtualization:

| OS | Image |
|----|-------|
| CentOS Stream 9 | `quay.io/containerdisks/centos-stream:9` |
| Fedora | `quay.io/containerdisks/fedora:latest` |
| Ubuntu 22.04 | `quay.io/containerdisks/ubuntu:22.04` |
| Debian | `quay.io/containerdisks/debian:latest` |

## Additional Resources

- [IBM Infrastructure Management Documentation](https://www.ibm.com/docs/en/infrastructure-management)
- [OpenShift Virtualization Documentation](https://docs.openshift.com/container-platform/latest/virt/about-virt.html)
- [KubeVirt Documentation](https://kubevirt.io/user-guide/)
- [Terraform KubeVirt Provider](https://registry.terraform.io/providers/kubevirt/kubevirt/latest/docs)

## Support

For issues related to:
- **IBM Infrastructure Management**: Contact IBM support or check IBM IM logs
- **OpenShift Virtualization**: Check OpenShift documentation and cluster logs
- **Terraform Configuration**: Review Terraform execution logs in IBM IM

## License

This configuration is provided as-is for educational and operational purposes.