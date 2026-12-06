# Applications

Kubernetes applications are defined as Kustomize resources in this directory and reconciled by Flux after the system layer is ready.

The current [kustomization.yaml](kustomization.yaml) enables LittleLink and OpenGym. Each application has its own subdirectory and deployment configuration.
