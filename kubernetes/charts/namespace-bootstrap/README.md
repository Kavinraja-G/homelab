# Namespace bootstrap chart

This chart creates one or more Kubernetes namespaces. Each entry requires a `name` and may include `labels` and `annotations`.

The cluster installs the chart through Flux. Namespace definitions are maintained in [kubernetes/system/namespaces.yaml](../../system/namespaces.yaml).

## Values example

```yaml
namespaces:
  - name: monitoring
    labels:
      environment: production
  - name: web-app
    annotations:
      owner: platform
```
