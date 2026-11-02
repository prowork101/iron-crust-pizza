resource "helm_release" "this" {
  name             = var.release_name
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true
  wait             = true
  timeout          = 900
  atomic           = true
  values = [yamlencode(merge({
    server = {
      service = { type = "ClusterIP" }
    }
    configs = {
      params = { "server.insecure" = false }
    }
  }, var.values))]
}
