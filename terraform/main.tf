provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  bucket_name = var.bucket_name != null ? var.bucket_name : "${var.project_id}-box-chatbot"
}

module "discovery_engine" {
  source = "./modules/discovery-engine"

  project_id    = var.project_id
  location      = var.location
  data_store_id = var.data_store_id
  engine_id     = var.engine_id
  display_name  = "BOX Program Chatbot"
}

module "static_website" {
  source = "./modules/static-website"

  project_id       = var.project_id
  bucket_name      = local.bucket_name
  location         = "US"
  widget_config_id = module.discovery_engine.widget_config_id

  depends_on = [module.discovery_engine]
}
