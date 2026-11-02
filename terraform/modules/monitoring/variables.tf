variable "name" {
  type = string
}

variable "alb_arn_suffix" {
  type = string
}

variable "alert_email" {
  type = string, default = ""
}

variable "log_retention_days" {
  type = number, default = 30
}
