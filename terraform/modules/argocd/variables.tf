variable "namespace" {
  type    = string
  default = "argocd"
}

variable "chart_version" {
  type        = string
  description = "Explicitly pinned Argo CD Helm chart version."
}

variable "release_name" {
  type    = string
  default = "argocd"
}

variable "values" {
  type    = any
  default = {
  }
}
