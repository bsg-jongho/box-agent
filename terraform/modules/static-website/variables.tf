variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "bucket_name" {
  type        = string
  description = "Cloud Storage bucket name"
}

variable "location" {
  type        = string
  description = "Cloud Storage bucket location"
  default     = "US"
}

variable "widget_config_id" {
  type        = string
  description = "Discovery Engine widget configuration ID for gen-search-widget"
}
