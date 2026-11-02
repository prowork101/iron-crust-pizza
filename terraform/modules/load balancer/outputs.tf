output "dns_name" {
  value = aws_lb.app.dns_name
}

output "zone_id" {
  value = aws_lb.app.zone_id
}

output "arn" {
  value = aws_lb.app.arn
}

output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}

output "https_listener_arn" {
  value = var.certificate_arn == "" ? null : aws_lb_listener.https[0].arn
}

output "arn_suffix" {
  value = aws_lb.app.arn_suffix
}
