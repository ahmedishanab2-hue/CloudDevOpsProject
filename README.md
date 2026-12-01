<p align="center">
  <img src="frontend/public/images/nti-logo.png" height="100"/>
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="frontend/public/images/ivolve-logo.png" height="100"/>
</p>

<h1 align="center" style="font-family: 'Poppins', sans-serif; color: #e0e0e0; font-size: 2.8rem;">
   DevOps Project
</h1>

<h3 align="center" style="font-family: 'Poppins', sans-serif; color: #b0bec5;">
  In Collaboration with iVolve Technologies
</h3>

<p align="center" style="max-width: 700px; font-size: 1.1rem; color: #cfd8dc;">
  This project represents the culmination of the DevOps training at the National Telecommunication Institute (NTI),
  in partnership with iVolve Technologies.
</p>

---

# iVolve DevOps Project

A microservices web application with user registration/login and a DevOps roadmap page, delivered with a full CI/CD
toolchain: Docker, Terraform, Ansible, Jenkins, Kubernetes and ArgoCD.

---

## 1. Architecture overview

### 1.1 Application architecture

```text
                          ┌─────────────────────┐
                          │       Browser       │
                          └──────────┬──────────┘
                                     │ HTTP
                                     ▼
                          ┌─────────────────────┐
                          │      Frontend       │
                          │  Node.js/Express    │
                          │        EJS          │
                          └──────────┬──────────┘
                          ┌──────────┴──────────┐
                          │                     │
                          │ HTTP                │ HTTP
                          ▼                     ▼
                 ┌─────────────────┐   ┌──────────────────┐
                 │  Auth Service   │   │ Roadmap Service  │
                 │  Python/Flask   │   │ Java/Spring Boot │
                 └────────┬────────┘   └──────────────────┘
                          │
                          ▼
                 ┌─────────────────┐
                 │      MySQL      │
                 └─────────────────┘
```

* **Frontend** is the only component exposed to users. It renders the UI, holds the user session and calls the backend
  services over HTTP. It never talks to MySQL directly.
* **Auth Service** owns registration, login and password hashing (`bcrypt`). It is the only service that reads/writes
  the `users` table in MySQL.
* **Roadmap Service** returns the static DevOps roadmap items consumed by the frontend after login.
* **MySQL 8.4** stores registered users. Locally it runs via Docker Compose; in Kubernetes it runs as a StatefulSet
  backed by an EBS volume.

### 1.2 Delivery architecture

```text
Developer push to GitHub (main)
          │
          ▼
Jenkins (EC2, configured by Ansible)
  1. docker build
  2. trivy scan
  3. push image to ECR
  4. sed image tag in k8s/*-deployment.yaml
  5. commit and push manifests back to GitHub
          │
          ▼
ArgoCD Application (argocd/application.yaml)
  watches k8s/ on main and syncs to the EKS cluster
          │
          ▼
EKS namespace ivolve
  Deployments, Services, MySQL StatefulSet, Ingress
```

### 1.3 Technology stack

| Layer | Technology |
| --- | --- |
| Frontend | Node.js 22, Express 5, EJS |
| Auth API | Python 3.12, Flask 3, mysql-connector-python, bcrypt |
| Roadmap API | Java 21, Spring Boot 3.5, Maven |
| Database | MySQL 8.4 |
| Containers | Docker, Docker Compose, Amazon ECR |
| Infrastructure | Terraform (VPC, subnets, IGW, NAT, NACL, EC2, EKS, ECR; S3 backend + DynamoDB locks) |
| Configuration | Ansible (roles for Java, Jenkins, Docker, Trivy; dynamic AWS EC2 inventory) |
| CI | Jenkins pipelines + shared library (`vars/ivolvePipeline.groovy`) |
| CD | ArgoCD Application syncing the `k8s/` Kustomization |
| Kubernetes | EKS, EBS CSI driver, AWS Load Balancer Controller (ALB Ingress) |

---

## 2. Repository layout

```text
.
├── argocd/
│   └── application.yaml              ArgoCD Application for continuous deployment
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/
│   │   ├── aws_ec2.yml               dynamic EC2 inventory
│   │   └── group_vars/all.yml
│   ├── playbooks/jenkins.yml
│   ├── requirements.yml
│   └── roles/                        java, jenkins, docker, trivy, awscli
├── auth-service/
│   ├── Dockerfile
│   ├── Jenkinsfile
│   ├── app.py
│   └── requirements.txt
├── frontend/
│   ├── Dockerfile
│   ├── Jenkinsfile
│   ├── package.json
│   ├── server.js
│   ├── public/
│   └── views/
├── roadmap-service/
│   ├── Dockerfile
│   ├── Jenkinsfile
│   ├── pom.xml
│   └── src/main/java/com/ivolve/roadmap/
├── k8s/
│   ├── kustomization.yaml
│   ├── namespace.yaml
│   ├── configmap.yaml
│   ├── secret.yaml
│   ├── storageclass.yaml
│   ├── mysql-headless-service.yaml
│   ├── mysql-statefulset.yaml
│   ├── frontend-deployment.yaml
│   ├── frontend-service.yaml
│   ├── auth-deployment.yaml
│   ├── auth-service.yaml
│   ├── roadmap-deployment.yaml
│   ├── roadmap-service.yaml
│   └── ingress.yaml
├── terraform/
│   ├── backend.tf
│   ├── backend.hcl.example
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   ├── bootstrap/                    creates the S3 state bucket and DynamoDB lock table
│   └── modules/                      network, server, eks, ecr
├── vars/
│   └── ivolvePipeline.groovy         Jenkins shared library step
├── docker-compose.yml
└── README.md
```

---

## 3. Services, ports and APIs

| Component | Port | Endpoint | Purpose |
| --- | --- | --- | --- |
| Frontend | 3000 | `GET /`, `GET /signup`, `GET /roadmap`, `POST /login`, `POST /signup`, `POST /logout` | Web UI and session |
| Auth Service | 5000 | `GET /health`, `POST /api/auth/signup`, `POST /api/auth/login` | Authentication API |
| Roadmap Service | 8080 | `GET /api/roadmap` | Roadmap data |
| MySQL | 3306 | TCP | User database |

Request body for `POST /api/auth/signup` and `POST /api/auth/login`:

```json
{
  "username": "john",
  "password": "********"
}
```

Environment variables:

| Service | Variable | Default / example |
| --- | --- | --- |
| Frontend | `AUTH_SERVICE_URL` | `http://auth-service:5000` |
| Frontend | `ROADMAP_SERVICE_URL` | `http://roadmap-service:8080` |
| Frontend | `SESSION_SECRET` | set from `ivolve-secret` in Kubernetes |
| Auth Service | `DB_HOST` | `mysql-headless` in Kubernetes, `mysql` in Compose |
| Auth Service | `DB_PORT` | `3306` |
| Auth Service | `DB_NAME` | `ivolve` |
| Auth Service | `DB_USER` | `ivolve` |
| Auth Service | `DB_PASSWORD` | from `ivolve-secret` (local dev: `ivolve@123`) |
| MySQL | `MYSQL_ROOT_PASSWORD` | from `ivolve-secret` (local dev: `root@123`) |
| MySQL | `MYSQL_DATABASE` | `ivolve` |
| MySQL | `MYSQL_USER` | `ivolve` |
| MySQL | `MYSQL_PASSWORD` | `ivolve@123` locally |

---

## 4. Setup instructions

### 4.1 Prerequisites

Local:

* Docker with the Compose plugin
* `git`, `curl`

AWS / cluster:

* AWS account with permissions for VPC, EC2, IAM, EKS, ECR, S3 and DynamoDB
* Terraform >= 1.5.0, AWS CLI, `kubectl`, Helm
* An EC2 key pair in the target region for the Jenkins server
* `ansible` with the `amazon.aws` collection `>=11.2.0` (required for tag-based dynamic inventory keys)
* GitHub credentials for Jenkins (push access to this repository)

### 4.2 Run locally with Docker Compose

The application source is vendored from `https://github.com/IbrahimAdel15/iVolveFinalProject.git` into
`auth-service/`, `roadmap-service/` and `frontend/` so local builds do not depend on the upstream repository.

```bash
git clone https://github.com/ahmedishanab2-hue/CloudDevOpsProject.git
cd CloudDevOpsProject
docker compose up -d --build
```

| Service | URL |
| --- | --- |
| Frontend | http://localhost:3000 |
| Auth health | http://localhost:5000/health |
| Roadmap API | http://localhost:8080/api/roadmap |
| MySQL | localhost:3306 |

Smoke test:

```bash
curl http://localhost:5000/health
curl http://localhost:8080/api/roadmap
curl -I http://localhost:3000/
```

Stop and remove the local stack (add `-v` to drop the MySQL volume):

```bash
docker compose down
```

### 4.3 Provision AWS infrastructure with Terraform

Create the backend resources first. S3 bucket names must be globally unique, so append your AWS account ID to the
default names:

```bash
cd terraform/bootstrap
terraform init
terraform apply \
  -var="state_bucket_name=cloud-devopsproject-terraform-state-<ACCOUNT_ID>" \
  -var="lock_table_name=cloud-devopsproject-terraform-locks-<ACCOUNT_ID>"
terraform output state_bucket_name
terraform output lock_table_name
```

Then configure and apply the main stack:

```bash
cd ..
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
```

Edit `terraform.tfvars` with your key pair name, allowed SSH/UI CIDRs and cluster settings. Edit `backend.hcl` so
`bucket` and `dynamodb_table` match the bootstrap outputs above. Both files are local-only (`.tfvars` is ignored by
Git; do not commit `backend.hcl`).

```bash
terraform init -backend-config=backend.hcl
terraform apply
terraform output
```

This creates the VPC (public/private subnets, IGW, NAT, NACL), the Jenkins EC2 instance, the EKS cluster with a managed
node group in private subnets, and the ECR repository. The S3 bucket stores Terraform state and the DynamoDB table
provides state locking.

### 4.4 Configure the Jenkins server with Ansible

The inventory discovers running instances tagged `Project=CloudDevOpsProject` and `Role=jenkins`.

```bash
ansible-galaxy collection install -r ansible/requirements.yml
export AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY_ID"
export AWS_SECRET_ACCESS_KEY="YOUR_SECRET_ACCESS_KEY"
export AWS_REGION=us-east-1
export JENKINS_SSH_KEY=~/.ssh/ivolve-jenkins.pem
ansible-playbook ansible/playbooks/jenkins.yml
```

The playbook installs Java 21, Jenkins, Docker, Trivy and AWS CLI, enables the Jenkins service and verifies them.
Jenkins is then available on the instance's public IP on port 8080.

### 4.5 Configure Jenkins pipelines

1. Add a shared library named `cloud-devops-shared` in Jenkins, pointing to this repository (`main` branch). The
   `vars/ivolvePipeline.groovy` file provides the `ivolvePipeline` step.
2. Create Jenkins credentials:
   * `aws-credentials`: username/password containing the AWS access key ID and secret access key.
   * `github-token`: secret text containing a GitHub token with write access to this repository.
3. Create three Pipeline jobs using `frontend/Jenkinsfile`, `auth-service/Jenkinsfile` and
   `roadmap-service/Jenkinsfile` from this repository.

Each run builds `./<service>`, scans the image with Trivy (`HIGH,CRITICAL`), pushes
`<ecr-registry>/cloud-devops-app:<service>-<BUILD_NUMBER>` to ECR, rewrites the image field in the matching
`k8s/<service>-deployment.yaml` and pushes the manifest change to `main`. ArgoCD performs the deployment.

### 4.6 Prepare the EKS cluster

Terraform installs the **Amazon EBS CSI Driver** EKS add-on and attaches `AmazonEBSCSIDriverPolicy` to the managed node
role, so `ivolve-storage` can provision gp3 volumes for the MySQL StatefulSet. It also tags public subnets with
`kubernetes.io/role/elb=1` and private subnets with `kubernetes.io/role/internal-elb=1`. The node group has
`AmazonEC2ContainerRegistryReadOnly`, so nodes can pull images from ECR in the same account.

Before the first sync, install the **AWS Load Balancer Controller** with IRSA to handle `ingressClassName: alb`. Create
an IAM role that trusts the OIDC issuer from `terraform output -raw eks_oidc_issuer` and attach
`arn:aws:iam::aws:policy/AmazonLoadBalancerControllerIAMPolicy`, then install the chart from the repository root:

```bash
helm repo add eks https://aws.github.io/eks-charts
helm repo update
helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  --namespace kube-system \
  --set clusterName="$(terraform -chdir=terraform output -raw eks_cluster_name)" \
  --set serviceAccount.create=true \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set 'serviceAccount.annotations.eks\.amazonaws\.com/role-arn=arn:aws:iam::<ACCOUNT_ID>:role/<ALB_CONTROLLER_ROLE>'
```

Point `kubectl` at the cluster:

```bash
aws eks update-kubeconfig --name "YOUR_EKS_CLUSTER_NAME" --region us-east-1
```

### 4.7 Set application secrets

`k8s/secret.yaml` contains placeholders. Replace them with real values through your secret-management process (for
example Sealed Secrets or External Secrets) **before** ArgoCD syncs the application, and do not commit plaintext
credentials. The keys are `mysql-root-password`, `mysql-user`, `mysql-password` and `session-secret`.

### 4.8 Deploy with ArgoCD

The Application manifest is committed at `argocd/application.yaml`. It watches `k8s/` on the `main` branch of this
repository, renders the Kustomization and syncs it into the `ivolve` namespace of the in-cluster EKS API server with
automatic sync, prune and self-heal enabled.

Install ArgoCD and apply the Application:

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm upgrade --install argocd argo/argo-cd --namespace argocd --create-namespace
kubectl apply -n argocd -f argocd/application.yaml
```

If ArgoCD is installed in a different namespace, change `metadata.namespace` in `argocd/application.yaml` before
applying. If the repository is public, no ArgoCD repository credential is required; add one in ArgoCD if it is private.

Useful commands:

```bash
argocd app get ivolve
argocd app sync ivolve
argocd app wait ivolve --health
kubectl get all,ingress -n ivolve
kubectl get ingress frontend-ingress -n ivolve \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

Open the ALB hostname in a browser, register a user, log in and confirm the roadmap page loads. Deleting the
Application also removes its deployed resources because of the `resources-finalizer.argocd.argoproj.io` finalizer.

---

## 5. Troubleshooting

| Symptom | Check |
| --- | --- |
| ArgoCD app is `OutOfSync` and never syncs | `argocd app get ivolve`, verify repo URL, branch `main` and path `k8s` |
| Pods in `ImagePullBackOff` | Confirm ECR image exists and node has ECR pull permission |
| MySQL pod `Pending` | EBS CSI driver installed and `ivolve-storage` StorageClass available |
| ALB not created | AWS Load Balancer Controller installed and public subnets tagged `kubernetes.io/role/elb=1` |
| Auth service unhealthy | MySQL secret values are real and the `users` table is reachable |
| Jenkins push fails | `github-token` credential has write access to the repository |
