# HomeLab

Infrastructure-as-code for a three-node Talos Kubernetes cluster, its supporting services, and applications hosted on VPS infrastructure.

## Platform overview

| Layer | Components | Purpose |
| --- | --- | --- |
| Provisioning | [OpenTofu](https://opentofu.org/), [Talos Linux](https://docs.siderolabs.com/talos) | Provision and configure the bare-metal cluster |
| Network | VLANs, OpenWrt, TP-Link Omada | Route and segment home network traffic |
| Kubernetes networking | [Cilium](https://cilium.io/) | CNI, load-balancer IPAM, L2 announcements, and Hubble |
| GitOps | [FluxCD](https://fluxcd.io/) | Reconcile Kubernetes resources from this repository |
| Platform services | Cert-Manager, External Secrets, Kubeseal, OpenEBS, Pangolin Newt, Reloader | Certificates, secrets, storage, and site connectivity |
| Monitoring | Prometheus and Grafana Operator | Metrics, dashboards, and alerting |
| Cluster applications | DailyRill, LittleLink and OpenGym | Applications running in Kubernetes |
| VPS applications | Pangolin, Pocket ID, and Uptime Kuma | Self-hosted services deployed with Docker Compose |
| Secrets | Bitwarden Secrets Manager, External Secrets, and Sealed Secrets | Store and deliver credentials without committing plaintext secrets |

## Repository layout

| Path | Contents |
| --- | --- |
| [infrastructure/cluster/](infrastructure/cluster/) | OpenTofu configuration for Talos, Cilium bootstrap, and Flux |
| [infrastructure/auth/](infrastructure/auth/) | OpenTofu configuration for Pocket ID OIDC clients |
| [kubernetes/](kubernetes/) | Flux entry points, platform services, charts, and application manifests |
| [ansible/](ansible/) | VPS host bootstrap for Docker and Doco-CD |
| [vps/](vps/) | Docker Compose stacks and deployment guidance |

## Deployment and reconciliation

OpenTofu provisions the Talos cluster and bootstraps Flux. Flux then reconciles the system services and applications from Git. Ansible prepares VPS hosts, while Doco-CD polls this repository and reconciles the Docker Compose stacks.

```mermaid
flowchart LR
    Git[Git repository] -->|Kubernetes manifests| Flux[FluxCD]
    Flux --> Cluster[Kubernetes cluster]
    Tofu[OpenTofu] -->|Provision and bootstrap| Cluster
    Bitwarden[Bitwarden Secrets Manager] --> ExternalSecrets[External Secrets]
    ExternalSecrets --> Cluster
    Ansible[Ansible] -->|Host bootstrap| VPS[VPS hosts]
    Git -->|Compose stacks| DocoCD[Doco-CD]
    DocoCD --> VPS
```

Kubernetes changes should be made in [kubernetes/](kubernetes/) and committed to Git. Flux applies them automatically; avoid making persistent changes directly in the cluster.

## Cluster and network

The cluster consists of three Lenovo ThinkCentre M700 Tiny nodes running Talos Linux. All three are control-plane nodes; there are currently no worker nodes.

```mermaid
flowchart TB
    subgraph cluster["Talos Kubernetes cluster"]
        cp1["Control plane 01"]
        cp2["Control plane 02"]
        cp3["Control plane 03"]
    end
```

The home network uses VLANs for separation, with routing and firewall rules managed by OpenWrt.

```mermaid
flowchart LR
    Internet((Internet)) --> Router["OpenWrt router"]
    Router -->|"802.1Q trunk"| Switch["Managed switch"]
    Switch -->|"VLAN 10"| MainRig["Main rig"]
    Switch -->|"VLAN 20"| Nodes["Talos nodes 01-03"]
```

| VLAN | Purpose |
| --- | --- |
| 10 | User and management devices |
| 20 | Talos Kubernetes nodes |
| 30 | Media devices |
| 40 | Guest devices |

The network design prioritizes segmentation, least-privilege inter-VLAN access, centralized routing, and avoiding direct WAN exposure of internal services.

## Hardware

### Network

| Device | Model | Platform | Role |
| --- | --- | --- | --- |
| Router | [D-Link M30](https://amzn.in/d/injpNRq) | OpenWrt | Routing, DHCP, NAT, and firewall |
| Switch | [TP-Link SG3210](https://amzn.in/d/caTUAhH) | Omada/OEM | VLANs and trunk ports |

### Compute

| Node | Platform | OS | CPU | Memory | Storage | Role |
| --- | --- | --- | --- | --- | --- | --- |
| Talos 01 | Lenovo ThinkCentre M700 Tiny | Talos Linux | Intel i5-6500T | 8 GB DDR4 | 256 GB SSD | Control plane |
| Talos 02 | Lenovo ThinkCentre M700 Tiny | Talos Linux | Intel i5-6500T | 8 GB DDR4 | 256 GB SSD | Control plane |
| Talos 03 | Lenovo ThinkCentre M700 Tiny | Talos Linux | Intel i5-6500T | 8 GB DDR4 | 256 GB SSD | Control plane |

The custom-built main rig is used for personal computing and administration; it is not part of the Kubernetes cluster.

## References

- [Talos Linux documentation](https://docs.siderolabs.com/talos)
- [Homelab networking: VLANs, subnets, and segmentation](https://www.virtualizationhowto.com/2025/10/home-lab-networking-101-vlans-subnets-and-segmentation-for-beginners/)
- [TP-Link Omada switch support](https://www.tp-link.com/in/support/faq/4094/)
