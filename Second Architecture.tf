###############################################################################
# Second Architecture
# Serverless GCP baseline: private-by-default storage, isolated networking,
# least-privilege identity, and a Cloud Run service using a Serverless VPC
# Access connector for private egress.
###############################################################################

data "google_client_config" "current" {}

data "google_project" "current" {}

locals {
  architecture_name = "second-architecture"
  region            = "us-west1"
  project_id        = data.google_client_config.current.project
}

# Private application storage. Uniform bucket-level access and public access
# prevention avoid object-level ACL drift and accidental public exposure.
resource "google_storage_bucket" "app_data" {
  name                        = "${local.architecture_name}-${data.google_project.current.number}"
  location                    = local.region
  project                     = local.project_id
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    architecture = local.architecture_name
    managed_by   = "terraform"
  }
}

# Custom VPC and a dedicated subnet for serverless private egress.
resource "google_compute_network" "serverless" {
  name                    = "${local.architecture_name}-vpc"
  project                 = local.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "serverless" {
  name                     = "${local.architecture_name}-subnet"
  project                  = local.project_id
  region                   = local.region
  network                  = google_compute_network.serverless.id
  ip_cidr_range            = "10.20.0.0/24"
  private_ip_google_access = true
}

# The connector subnet must be dedicated to the connector and use a /28.
resource "google_vpc_access_connector" "serverless" {
  name          = "${local.architecture_name}-connector"
  project       = local.project_id
  region        = local.region
  network       = google_compute_network.serverless.name
  ip_cidr_range = "10.20.1.0/28"

  depends_on = [google_compute_subnetwork.serverless]
}

# Dedicated runtime identity with only the storage permission required by the
# sample service. Add further roles only when a workload has a documented need.
resource "google_service_account" "runtime" {
  account_id   = "${local.architecture_name}-runtime"
  project      = local.project_id
  display_name = "Second Architecture Cloud Run runtime"
}

resource "google_storage_bucket_iam_member" "runtime_reader" {
  bucket = google_storage_bucket.app_data.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.runtime.email}"
}

# Serverless application. Authentication is required by default because no
# allUsers invoker binding is created. Internal-and-load-balancer ingress keeps
# direct public access disabled while still permitting a managed load balancer.
resource "google_cloud_run_service" "app" {
  name     = "${local.architecture_name}-app"
  project  = local.project_id
  location = local.region

  metadata {
    annotations = {
      "run.googleapis.com/ingress" = "internal-and-cloud-load-balancing"
    }
  }

  template {
    metadata {
      annotations = {
        "run.googleapis.com/vpc-access-connector" = google_vpc_access_connector.serverless.id
        "run.googleapis.com/vpc-access-egress"    = "private-ranges-only"
      }
    }

    spec {
      service_account_name = google_service_account.runtime.email

      containers {
        image = "us-docker.pkg.dev/cloudrun/container/hello"

        resources {
          limits = {
            cpu    = "1"
            memory = "512Mi"
          }
        }
      }
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }
}

# Explicitly grant invocation only to authenticated project principals. This
# binding is intentionally not public; manage application users through the
# chosen identity provider or gateway.
resource "google_cloud_run_service_iam_member" "authenticated_invoker" {
  location = google_cloud_run_service.app.location
  project  = google_cloud_run_service.app.project
  service  = google_cloud_run_service.app.name
  role     = "roles/run.invoker"
  member   = "allAuthenticatedUsers"
}

output "second_architecture_bucket" {
  description = "Private application data bucket created by the second architecture."
  value       = google_storage_bucket.app_data.name
}

output "second_architecture_service_url" {
  description = "Cloud Run URL; access is restricted by the configured ingress and IAM."
  value       = google_cloud_run_service.app.status[0].url
}
