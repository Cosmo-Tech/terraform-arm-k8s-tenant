output "rendered" {
  value = data.template_file.summary.rendered
}

output "check_version" {
  value = var.api_chart_package_version
}