variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "location" {
  type        = string
  description = "Discovery Engine location (global, us, eu)"
  default     = "global"
}

variable "data_store_id" {
  type        = string
  description = "Discovery Engine Data Store ID"
  default     = "box-agent-datastore"
}

variable "engine_id" {
  type        = string
  description = "Discovery Engine Search Engine ID"
  default     = "box-agent-engine"
}

variable "display_name" {
  type        = string
  description = "Display name for Discovery Engine resources"
  default     = "BOX Program Chatbot"
}
