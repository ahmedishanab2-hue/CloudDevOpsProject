# iVolve DevOps Project

This is my final project for the DevOS training at NTI in collaboration with iVolve Technologies.
It's a simple microservices web app (register/login + a DevOps roadmap page) with a full CI/CD pipeline.

## What's inside

- **frontend/** — Node.js/Express app that serves the UI and handles sessions
- **auth-service/** — Python Flask API for signup/login, talks to MySQL
- **roadmap-service/** — Java Spring Boot API that returns the roadmap data
- **k8s/** — Kubernetes manifests for everything (deployments, services, ingress, MySQL statefulset)
- **terraform/** — AWS infrastructure (VPC, EKS, ECR, EC2 for Jenkins)
- **ansible/** — sets up the Jenkins server (installs Java, Docker, Trivy, etc.)
- **argocd/** — ArgoCD application that watches `k8s/` and syncs to the cluster
- **vars/** — Jenkins shared library pipeline

## How it works

Push to GitHub → Jenkins builds the Docker image → Trivy scans it → pushes to ECR → updates the k8s manifest → ArgoCD picks it up and deploys to EKS.

## Run it locally

```bash
docker compose up -d --build
```

Then open http://localhost:3000. Auth API is on 5000, roadmap API on 8080, MySQL on 3306.

To stop:
```bash
docker compose down
```

## Deploy to AWS

**1. Create the Terraform state backend first:**
```bash
cd terraform/bootstrap
terraform init
terraform apply -var="state_bucket_name=your-state-bucket" -var="lock_table_name=your-lock-table"
```

**2. Set up the main infrastructure:**
```bash
cd ..
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
# edit both files with your values
terraform init -backend-config=backend.hcl
terraform apply
```

This creates the VPC, EKS cluster, ECR repo, and a Jenkins EC2 instance.

**3. Configure Jenkins with Ansible:**
```bash
ansible-galaxy collection install -r ansible/requirements.yml
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
ansible-playbook ansible/playbooks/jenkins.yml
```

**4. Set up Jenkins:**
- Add a shared library called `cloud-devops-shared` pointing to this repo
- Create credentials: `aws-credentials` (AWS keys) and `github-token` (GitHub PAT)
- Create 3 pipeline jobs using the Jenkinsfiles in `frontend/`, `auth-service/`, `roadmap-service/`

**5. Deploy with ArgoCD:**
```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm upgrade --install argocd argo/argo-cd -n argocd --create-namespace
kubectl apply -n argocd -f argocd/application.yaml
```

Make sure to replace the placeholders in `k8s/secret.yaml` with real values before deploying.

## Tech stack

Node.js, Express, Python Flask, Java Spring Boot, MySQL, Docker, Terraform, Ansible, Jenkins, Kubernetes (EKS), ArgoCD, Trivy.

## Ports

| Service | Port |
|---------|------|
| Frontend | 3000 |
| Auth | 5000 |
| Roadmap | 8080 |
| MySQL | 3306 |

## Troubleshooting

- **ArgoCD out of sync?** Check `argocd app get ivolve`
- **ImagePullBackOff?** Make sure the image exists in ECR
- **MySQL pod pending?** EBS CSI driver needs to be installed
- **No ALB?** AWS Load Balancer Controller needs to be running and subnets tagged properly
