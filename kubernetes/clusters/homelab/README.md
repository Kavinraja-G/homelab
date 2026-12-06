# Homelab cluster entry points

This directory contains the Flux resources that connect the cluster to the repository.

- [system.yaml](system.yaml) reconciles platform services from `kubernetes/system`.
- [apps.yaml](apps.yaml) reconciles applications from `kubernetes/apps` after the system layer is ready.
- [namespaces.yaml](namespaces.yaml) installs the namespace-bootstrap chart with definitions from `kubernetes/system/namespaces.yaml`.
- [flux-system/](flux-system/) contains the Flux instance configuration.

OpenTofu bootstraps Flux on the Talos cluster. After bootstrap, commit Kubernetes changes to Git and let Flux reconcile them.
