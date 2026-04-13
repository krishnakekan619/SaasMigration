# Monitoring Infrastructure (Prometheus & Grafana)
# Manages the observability stack via Helm.

resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  version    = "56.0.0"

  values = [
    file("${path.module}/../../helm/values/prometheus-values.yaml")
  ]

  depends_on = [module.eks]
}

# Grafana is often included in kube-prometheus-stack, 
# but we can also deploy it separately for more control.
# Here we use the stack's built-in Grafana but override values.
