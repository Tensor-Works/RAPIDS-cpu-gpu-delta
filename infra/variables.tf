variable "databricks_host" {
  description = "Databricks workspace URL (https://...)" 
  type        = string
}

variable "databricks_token" {
  description = "Databricks PAT"
  type        = string
  sensitive   = true
}

variable "spark_version" {
  description = "Databricks GPU ML runtime (e.g., 14.3.x-gpu-ml-scala2.12)"
  type        = string
  default     = "14.3.x-gpu-ml-scala2.12"
}

variable "node_type_id" {
  description = "Cloud GPU node type (e.g., g5.xlarge on AWS)"
  type        = string
  default     = "g5.xlarge"
}

variable "num_workers" {
  description = "Number of workers"
  type        = number
  default     = 1
}

variable "github_repo_url" {
  description = "GitHub repository URL for this project"
  type        = string
}