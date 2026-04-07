<div align="center">
  <img src="https://readme-typing-svg.demolab.com/?font=Fira+Code&weight=700&size=45&pause=1000&color=844FBA&center=true&vCenter=true&width=500&lines=TERRAFORM;Infrastructure+as+Code" alt="Animated Terraform Logo" />
</div>

# Modular GCP Infrastructure Demo

This repository contains a modularized, foundational Terraform configuration designed for Google Cloud Platform (GCP). It demonstrates best practices for separating configuration files (`variables.tf`, `provider.tf`, `outputs.tf`) rather than using a single `main.tf`.

The goal of this project is to showcase standard IAC workflows: initializing providers, applying configurations, managing state, and visualizing resource dependencies.

## Key Features

* **Modular Design:** Separate files for clean, logical resource management.
* **GCP Provider Setup:** Configured for project `qwiklabs-gcp-03-999e313cd296` in `europe-west1-c`.
* **Infrastructure Management:** Simple VM creation workflow on the default network.
* **Dependency Visualization:** Includes a dependency graph image.

---

## Getting Started

### Prerequisites

* A configured Google Cloud Platform project.
* The `gh` (GitHub CLI) installed and authenticated (`gh auth login`).
* The Terraform CLI installed.

### File Structure Overview

* `provider.tf`: Defines the GCP provider, version requirements, and target project/region/zone.
* `instance.tf`: Declares the `google_compute_instance` resource and its basic network settings.
* `variables.tf`: Defines variables for reusability.
* `outputs.tf`: Declares the values Terraform will output upon successful application.
* `graph.png`: A visual export of the resource dependencies.

### Standard Workflow

Run these commands in sequence to manage the infrastructure:

1.  **Initialization:** Download the necessary provider plugins.
    ```bash
    terraform init
    ```

2.  **Planning:** Generate and review the execution plan.
    ```bash
    terraform plan
    ```

3.  **Application:** Apply the changes to build the infrastructure.
    ```bash
    terraform apply
    ```

4.  **Destruction:** Destroy the resources managed by this configuration.
    ```bash
    terraform destroy
    ```

## Visualizing Dependencies

The infrastructure defined in this repo has the following dependency structure:

<img src="./graph.png" width="600" alt="Terraform Resource Dependency Graph" />
<img src="./graph.png" width="600" alt="Terraform Resource Dependency Graph" />
EOF<img src="./graph.png" width="600" alt="Terraform Resource Dependency Graph" />

