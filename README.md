# Infrastructure as code: dev and prod deployment

Terraform creates a network and a health-checked web server on local Docker.
Needs Terraform and Docker. No cloud account or cost.

## Deploy
    terraform init
    terraform workspace new dev
    terraform apply -var-file=dev.tfvars      # http://localhost:8081
    terraform workspace new prod
    terraform apply -var-file=prod.tfvars     # http://localhost:8082

## Release and roll back (prod)
    terraform workspace select prod
    terraform apply -var-file=prod.tfvars -var release=v2
    terraform apply -var-file=prod.tfvars -var release=v1

The container is replaced on each release, so expect a short outage.

## Detect drift
Run `docker rm -f audit-web-dev`, then select the dev workspace and run
`terraform plan -var-file=dev.tfvars`. It shows the container must be recreated.

## Remove
Run `terraform destroy -var-file=<env>.tfvars` in each workspace.
