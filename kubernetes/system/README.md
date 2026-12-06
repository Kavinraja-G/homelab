# System services

This directory contains platform services installed after the Talos cluster is provisioned. Flux reconciles these resources from the cluster's [system entry point](../clusters/homelab/system.yaml).

Use this layer for cluster-wide services such as networking, certificates, secrets, storage, monitoring, and Pangolin site connectivity. Application-specific workloads belong in [kubernetes/apps/](../apps/).
