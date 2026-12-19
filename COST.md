# Lab 5 - Cloud Cost Comparison

## Pricing assumptions

- Source: Azure Pricing Calculator
- Estimate date: December 19, 2026
- Currency: USD
- Regions: West US (AKS and monitoring), East US 2 (Container Apps)
- Pricing model: Pay-as-you-go

### AKS configuration

- 1 AKS cluster (No SLA, non-production).
- 2 Linux D2 v3 nodes (2 vCPUs and 8 GB RAM each).
- 730 running hours per month.
- 2 Standard HDD managed OS disks (32 GB each).
- Standard Load Balancer with 1 rule and 10 GB monthly data.
- Azure Monitor with 0.5 GB of Analytics Logs per day.

### Azure Container Apps configuration

- Consumption plan.
- 0.5 vCPU and 1 GiB memory per replica.
- 1 million requests per month.
- 20 concurrent requests per container app.
- Estimated execution time: 300 ms per request.
- Minimum replicas: 0 (scale to zero).
- Estimated active usage: 15,000 seconds per month.

## Estimated monthly costs

| Component | AKS | Container Apps |
|---|---:|---:|
| Cluster management | $0.00 | Included |
| Compute | $170.82 | $0.00 |
| Managed OS disks | $3.07 | Not required |
| Load Balancer | $18.30 | Included ingress |
| Monitoring | $29.90 | $29.90* |
| HTTP requests | Included | $0.00 |
| **Total per month** | **$222.09** | **$29.90*** |

*Container Apps compute and request costs are $0.00 in the
calculator because the assumed usage falls within the monthly
free allowance. For a comparable monitoring scenario, the same
$29.90 monitoring budget is assumed for Container Apps.

These are estimates, not actual charges. Additional networking,
logging, storage and other services may increase the total.

## When each option wins

AKS is a better choice for continuously running workloads that
require full Kubernetes control, custom networking and GitOps.

Azure Container Apps is a better choice for small or intermittent
ML services because scaling to zero reduces idle compute costs.

For a low-traffic churn prediction API, I would choose Container
Apps to reduce costs, but AKS is preferable when advanced
orchestration and greater infrastructure control are required.
