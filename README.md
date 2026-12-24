# Azure Linux VM with Nginx

Provision an Ubuntu Linux virtual machine (VM) in Azure with the Azure CLI, secure it with SSH key authentication and Network Security Group (NSG) rules, and serve a web page with Nginx.

## 1. Scenario

Projects 01 and 02 use platform-managed, serverless services. This project demonstrates infrastructure as a service (IaaS), where you manage the operating system and server software.

By the end of this project, you will have:

- An Ubuntu 22.04 VM running in Azure.
- An SSH key pair for passwordless, encrypted administration.
- Inbound access for SSH on TCP port 22 and HTTP on TCP port 80.
- An active Nginx web server.
- A repeatable Nginx installation script.

## 2. Architecture

Creating a VM also creates or uses several related Azure resources:

| Resource | Purpose |
| --- | --- |
| Virtual machine | Runs Ubuntu Linux. |
| Managed OS disk | Stores the Ubuntu operating system and data. |
| Virtual network and subnet | Provides private network connectivity. |
| Public IP address | Provides an internet-facing address for the VM. |
| Network interface (NIC) | Connects the VM to the virtual network. |
| Network Security Group (NSG) | Filters inbound and outbound network traffic. |
| SSH key pair | Authenticates the administrator without a password. |
| Nginx | Serves the web page on TCP port 80. |

## 3. Prerequisites

Before starting, install and configure:

- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- An Azure subscription
- SSH client support on the local machine

Confirm that Azure CLI is available:

```bash
az version
```

Sign in and verify the active subscription:

```bash
az login
az account show --output table
```

If needed, select another subscription:

```bash
az account set --subscription "<SUBSCRIPTION_ID_OR_NAME>"
```

> Run the provisioning commands from the local machine. The VM setup commands are run over SSH on the VM.

## 4. Provision Azure Resources

### 4.1 Create a Resource Group

```bash
az group create \
  --name rg-project03-vm-nginx \
  --location eastus
```

### 4.2 Create the Linux VM

```bash
az vm create \
  --resource-group rg-project03-vm-nginx \
  --name vm-nginx-01 \
  --image Ubuntu2204 \
  --size Standard_B2s \
  --admin-username azureuser \
  --generate-ssh-keys \
  --public-ip-sku Standard \
  --os-disk-size-gb 30 \
  --storage-sku Standard_LRS
```

Azure automatically:

- Generates `~/.ssh/id_rsa` and `~/.ssh/id_rsa.pub` if they do not exist.
- Creates the VM, NIC, public IP address, virtual network, subnet, OS disk, and NSG.
- Adds an inbound SSH rule for TCP port 22.

To retrieve the public IP address:

```bash
az vm list-ip-addresses \
  --resource-group rg-project03-vm-nginx \
  --name vm-nginx-01 \
  --output table
```

### 4.3 Open HTTP Port 80

```bash
az vm open-port \
  --resource-group rg-project03-vm-nginx \
  --name vm-nginx-01 \
  --port 80 \
  --priority 1001
```

The SSH rule normally has lower priority and must remain allowed. The NSG rule for HTTP allows inbound TCP traffic from the internet on port 80.

## 5. Connect to the VM

Replace `<PUBLIC_IP>` with the public IP address returned in the previous step:

```bash
ssh azureuser@<PUBLIC_IP>
```

On the first connection, confirm the VM's SSH host fingerprint before continuing.

## 6. Install and Configure Nginx

There are two supported ways to run the setup script.

### 6.1 Copy and Run the Repository Script

From the local project directory, copy [install-nginx.sh](install-nginx.sh) to the VM:

```bash
scp install-nginx.sh azureuser@<PUBLIC_IP>:~/install-nginx.sh
```

SSH into the VM:

```bash
ssh azureuser@<PUBLIC_IP>
```

Make the script executable and run it:

```bash
chmod +x ~/install-nginx.sh
sudo ~/install-nginx.sh
```

The script updates packages, installs Nginx, enables and starts the service, and replaces the default landing page.

### 6.2 Run the Script through SSH

From the local project directory:

```bash
ssh azureuser@<PUBLIC_IP> 'sudo bash -s' < install-nginx.sh
```

## 7. Verify the Deployment

### 7.1 Check Nginx from the VM

```bash
sudo systemctl status nginx --no-pager
curl http://localhost
```

The service status should be `active (running)`, and the page content should return HTML.

### 7.2 Open the Website

Open this address in a browser:

```text
http://<PUBLIC_IP>
```

You can also test the HTTP endpoint from your local machine:

```bash
curl -I http://<PUBLIC_IP>
```

An HTTP `200 OK` response confirms that Nginx is reachable through the NSG.

## 8. Useful Azure CLI Commands

List VM resources:

```bash
az vm list \
  --resource-group rg-project03-vm-nginx \
  --output table
```

Inspect VM details:

```bash
az vm show \
  --resource-group rg-project03-vm-nginx \
  --name vm-nginx-01 \
  --output table
```

Stop the VM to reduce compute charges:

```bash
az vm deallocate \
  --resource-group rg-project03-vm-nginx \
  --name vm-nginx-01
```

Start the VM again:

```bash
az vm start \
  --resource-group rg-project03-vm-nginx \
  --name vm-nginx-01
```

List NSG rules:

```bash
az network nsg list \
  --resource-group rg-project03-vm-nginx \
  --output table
```

## 9. Cleanup

Delete the resource group and every resource it contains:

```bash
az group delete \
  --name rg-project03-vm-nginx \
  --yes \
  --no-wait
```

Use this command only when the project is no longer needed.

## 10. Troubleshooting

| Problem | Check |
| --- | --- |
| SSH connection is refused or times out | Confirm the VM is running and the public IP is current. Also verify that TCP port 22 is allowed by the NSG. |
| Browser cannot reach the site | Confirm TCP port 80 is open, Nginx is active, and the VM has a public IP address. |
| SSH key authentication fails | Confirm you are using the matching key and the `azureuser` account. Test with `ssh -v azureuser@<PUBLIC_IP>`. |
| Nginx is not running | Run `sudo systemctl status nginx --no-pager` and review the service log with `sudo journalctl -u nginx --no-pager`. |

## 11. Key Concepts

- **IaaS:** The VM operating system and installed software are managed by you rather than fully managed by Azure.
- **Azure CLI:** Commands create and manage infrastructure consistently and can be stored in scripts.
- **NSG:** Network rules control which traffic can reach the VM.
- **SSH keys:** Public-key cryptography provides stronger authentication than passwords.
- **Nginx:** A Linux web server that serves static or dynamic content over HTTP.
- **Infrastructure as code:** This CLI workflow provides a foundation for repeatable provisioning with tools such as Bicep or Terraform.
