# ☸️ Kubernetes

[🏠 Repository home](../README.md) · [📂 Kubernetes folder](../Kubernetes/)

[useful-commands.info](../Kubernetes/useful-commands.info) collects `kubectl` aliases and command references for working with Kubernetes clusters.

## 📋 Prerequisites

Install [kubectl](https://kubernetes.io/docs/tasks/tools/) and configure access to a cluster for commands that query or modify it.

## ⚡ Quick start

```powershell
kubectl config get-contexts
kubectl cluster-info
kubectl get nodes
kubectl get pods -n <namespace>
kubectl logs <pod-name> -n <namespace>
```

Replace the placeholders before running the commands. For more examples, see the [kubectl quick reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/) and the [Kubernetes documentation](https://kubernetes.io/docs/).
