resource "google_discovery_engine_data_store" "main" {
  location          = var.location
  data_store_id     = var.data_store_id
  display_name      = "${var.display_name} Data Store"
  industry_vertical = "GENERIC"
  content_config    = "NO_CONTENT"
  solution_types    = ["SOLUTION_TYPE_SEARCH"]
}

resource "google_discovery_engine_search_engine" "main" {
  engine_id        = var.engine_id
  collection_id    = "default_collection"
  location         = var.location
  display_name     = var.display_name
  data_store_ids   = [google_discovery_engine_data_store.main.data_store_id]

  search_engine_config {
    search_tier    = "SEARCH_TIER_STANDARD"
    search_add_ons = ["SEARCH_ADD_ON_LLM"]
  }

  depends_on = [google_discovery_engine_data_store.main]
}

locals {
  widget_config_id = "${var.project_id}_${var.location}_default_collection_${var.engine_id}"
}
