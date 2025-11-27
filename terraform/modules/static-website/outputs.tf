output "bucket_name" {
  description = "Created bucket name"
  value       = google_storage_bucket.website.name
}

output "bucket_url" {
  description = "Bucket URL (gs://...)"
  value       = google_storage_bucket.website.url
}

output "website_url" {
  description = "Static website URL"
  value       = "https://storage.googleapis.com/${google_storage_bucket.website.name}/index.html"
}

output "index_object_url" {
  description = "index.html download URL"
  value       = google_storage_bucket_object.index.media_link
}
