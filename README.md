# salon-infra

Infrastructure for the salon booking platform
([salon-backend](https://github.com/Salon-Web-App/salon-backend),
[salon-frontend](https://github.com/Salon-Web-App/salon-frontend)).

Stage 1 is in progress, see [homelab](homelab) and [cloudflare](cloudflare). Each stage adds its own
folder:

| Stage | Target                                                              | Tools                                           |
| ----- | ------------------------------------------------------------------- | ----------------------------------------------- |
| 1     | Self-hosted server (Ubuntu Server 24.04) behind a Cloudflare Tunnel | Ansible, Terraform (Cloudflare), Docker Compose |
| 2     | AWS: ECS Fargate, RDS, ElastiCache, ALB                             | Terraform, GitHub Actions OIDC                  |
| 3     | Kubernetes (k3s) with GitOps                                        | Helm, Argo CD                                   |

All infrastructure for the platform lives in this one repo, separate from the
application repos, because it changes on a different schedule and needs
different permissions to apply.

## Conventions

- No secrets in git: no `.tfvars` with credentials, no state files.
- Every change goes through a pull request with the `terraform plan` output.
- Demo environments on AWS are destroyed when not in use.

## License

[MIT](LICENSE)
