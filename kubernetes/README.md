# Kubernetes

This directory contains the Flux configuration, Helm charts, platform services, and applications for the homelab cluster.

## Structure

- [clusters/](clusters/) contains cluster-specific Flux entry points.
- [system/](system/) contains platform services, including Cilium, Cert-Manager, External Secrets, Pangolin Newt, and monitoring.
- [apps/](apps/) contains application workloads such as DailyRill, LittleLink and OpenGym.
- [charts/](charts/) contains custom Helm charts.

## Workflow

OpenTofu bootstraps Flux on the cluster. Flux reconciles the system layer first, then applications. Make persistent changes in Git and allow Flux to apply them; avoid editing managed resources directly in the cluster.
