
# aws-saas-starter – Terraform + GitHub Actions (multi-région)

- Front multi-région: **us-east-1** → **us-west-1** (CRR + CloudFront failover)
- Backend (API/Lambda/DynamoDB/SQS/Cognito) : **us-east-1**
- Backend Terraform: bucket `tf-state-728182301123-main` + table `tf-locks`

## Déploiement rapide
```bash
make bootstrap AWS_REGION=us-east-1
make init
make plan ENV=dev
make apply ENV=dev
```

### Noms effectifs (par environnement)
- dev  : artefacts → `aws-saas-starter-dev-artifacts`
- prod : artefacts → `aws-saas-starter-prod-artifacts`

### OIDC
Rôle assumé par GitHub Actions:
`arn:aws:iam::728182301123:role/GitHubActionsRole`
