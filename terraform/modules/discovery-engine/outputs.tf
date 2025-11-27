output "data_store_name" {
  description = "Full resource path of the Data Store"
  value       = google_discovery_engine_data_store.main.name
}

output "data_store_id" {
  description = "Data Store ID"
  value       = google_discovery_engine_data_store.main.data_store_id
}

output "engine_name" {
  description = "Full resource path of the Search Engine"
  value       = google_discovery_engine_search_engine.main.name
}

output "engine_id" {
  description = "Search Engine ID"
  value       = google_discovery_engine_search_engine.main.engine_id
}

output "widget_config_id" {
  description = "Widget configuration ID for gen-search-widget"
  value       = local.widget_config_id
}

output "genai_enabled" {
  description = "Whether GenAI (SEARCH_ADD_ON_LLM) is enabled"
  value       = true
}
