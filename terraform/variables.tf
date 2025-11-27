variable "project_id" {
  type        = string
  description = "GCP Project ID"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be 6-30 characters, lowercase letters, digits, and hyphens."
  }
}

variable "region" {
  type        = string
  description = "GCP region for resources"
  default     = "us-central1"
}

variable "location" {
  type        = string
  description = "Discovery Engine location (global, us, eu)"
  default     = "global"

  validation {
    condition     = contains(["global", "us", "eu"], var.location)
    error_message = "Location must be one of: global, us, eu."
  }
}

variable "data_store_id" {
  type        = string
  description = "Discovery Engine Data Store ID"
  default     = "box-chatbot-datastore"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.data_store_id))
    error_message = "Data Store ID must start with a letter and contain only lowercase letters, digits, and hyphens."
  }
}

variable "engine_id" {
  type        = string
  description = "Discovery Engine Search Engine ID"
  default     = "box-chatbot-engine"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.engine_id))
    error_message = "Engine ID must start with a letter and contain only lowercase letters, digits, and hyphens."
  }
}

variable "bucket_name" {
  type        = string
  description = "Cloud Storage bucket name for static website (defaults to {project_id}-box-chatbot)"
  default     = null
}
