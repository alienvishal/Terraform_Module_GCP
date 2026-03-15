resource "google_compute_instance" "vm" {
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone

  allow_stopping_for_update = true

  labels = merge(
  var.labels,
  {
    env            = var.env
    auto-shutdown  = var.auto_shutdown
    auto-start     = var.auto_start
    owner          = "cpai"
    deployment     = "terraform"
  })

  boot_disk {
    initialize_params {
      image = var.os_disk != null ? var.os_disk.image : null
      size  = var.os_disk != null ? var.os_disk.size  : null
      type = var.os_disk != null ? var.os_disk.type  : null
      labels = merge(
        var.labels,
        {
          env            = var.env
          owner          = "cpai"
          deployment     = "terraform"
        })
    }
    kms_key_self_link = var.is_os_disk_encypted ? var.crypto_key_id : null
  }

  # Attach Data disk to VM
  dynamic attached_disk {
    for_each = google_compute_disk.data_disks
    content {
      source = attached_disk.value.id
      device_name = "docker-data"
    }
  }

  connection {
    type        = "ssh"
    user        = var.ssh_user
    private_key = file(var.ssh_private_key)
    host        = self.network_interface[0].access_config[0].nat_ip
  }

  provisioner "file" {
    source      = "${path.root}/scripts/postVM"
    destination = "/tmp/scripts"
  }

  provisioner "remote-exec" {
    inline = [
      "hostname",
      "echo Setting up Perimission",
      "chmod +x /tmp/scripts/*.sh",
      "cd /tmp/scripts",
      "sudo ./mount_datadrive.sh",
      "./docker_setup.sh",
      "./install_az.sh"
    ]
  }

  network_interface {
    subnetwork = var.subnet_id

    access_config {
      nat_ip = google_compute_address.static_ip.address
    }
  }

  dynamic service_account {
    for_each = var.is_managed_identity ? {  vm_sa=true  } : {}
    content {
      email  = google_service_account.vm_sa[service_account.key].email
      scopes = var.sa_scopes
    }
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${file(var.ssh_public_key)}"
  }

  tags = var.tags
}

# Create Data Disks Dynamically
resource "google_compute_disk" "data_disks" {
  for_each = { for disk in var.data_disks : disk.name => disk }

  name    = each.value.name
  type    = each.value.type
  zone    = var.zone
  size    = each.value.size
  labels  =  merge(
    var.labels,
    {
      env            = var.env
      owner          = "cpai"
      deployment     = "terraform"
    })

  dynamic disk_encryption_key {
    for_each = var.is_data_disk_encypted ? [1] : []
    content {
      kms_key_self_link = var.crypto_key_id
    }
  }
}

# Attach the policy to the os disk
resource "google_compute_disk_resource_policy_attachment" "boot_disk_policy" {
  count = var.snapshot_policy_name != null && var.snapshot_boot_disk ? 1 : 0

  name = var.snapshot_policy_name
  disk = basename(google_compute_instance.vm.boot_disk[0].source)
  zone = var.zone
}

# Attach the policy to the data disk
resource "google_compute_disk_resource_policy_attachment" "data_disk_policy" {
  for_each = var.snapshot_policy_name != null && var.snapshot_data_disks ? google_compute_disk.data_disks : {}

  name = var.snapshot_policy_name
  disk = each.value.name
  zone = var.zone
}

# Create Service Account for VM
resource "google_service_account" "vm_sa" {
  for_each = var.is_managed_identity ? {  vm_sa=true  } : {}
  account_id = "sa-leah-${split("-", var.vm_name)[2]}"
  display_name = "VM Managed Identity"
  project = var.project_id
}

# Assign IAM Role to the Service Account
resource "google_project_iam_member" "secret_access" {
  for_each = var.is_managed_identity ? toset(var.iam_roles) : []
  project = var.project_id
  role = each.value
  member = "serviceAccount:${google_service_account.vm_sa["vm_sa"].email}"
}

# Create Static Public IP Address
resource "google_compute_address" "static_ip" {
  name   = var.pip_name
  region = var.region
  labels = merge(
    var.labels,
    {
      env            = var.env
      owner          = "cpai"
      deployment     = "terraform"
    }
  )
}