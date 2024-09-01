# Deploying add-ons

We have created a fully private EKS cluster, but to deploy an application or add-on, we need to understand and implement the following things:

- Since this is a private EKS cluster, the cluster can only pull images from Amazon ECR via an endpoint. So, to deploy anything on the EKS cluster, we need to push the Docker images in ECR.

- We need to set up `IRSA` via OIDC, which is an important component to configure the service account with permissions defined in the IAM role.

- We need to install `Cluster Autoscaler` to scale the worker node in case the number of Pods increases, due to more traffic to existing Pods, and needs extra worker nodes to run on.

- We need to configure the `Amazon EBS CSI` driver for the storage class, which manages the life cycle of Amazon EBS volumes for persistent volumes.

## Creating copies of container images in ECR

Since our cluster is private and doesn't have internet access, it can't pull the images from the public registry. Instead, we need to pull the public images in the bastion server and push them to ECR. We have created the ECR VPC endpoint, via which the EKS cluster can communicate with ECR and pull the Docker images to run the Pod.

To create a local copy of images in ECR, perform the following steps:

1. Create a k8-dashboard ECR repository

2. Connect your bastion server using SSH and download the two Docker images, which will be used to spin up Kubernetes dashboard pods:

```sh
# Pull the images
docker pull kubernetesui/metrics-scraper:v1.0.6
docker pull kubernetesui/dashboard:v2.3.0

# Log into ECR
ACCOUNT_ID=""
REGION=""
aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com

# Tag the images
docker tag kubernetesui/dashboard:v2.3.0 ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/dso-eks-dashboard:ui
docker tag kubernetesui/metrics-scraper:v1.0.6${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/dso-eks-dashboard:scraper

# Push the images
docker push ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/dso-eks-dashboard:ui
docker push ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/dso-eks-dashboard:scraper

# Download the deployment file
wget https://raw.githubusercontent.com/kubernetes/dashboard/v2.3.0/aio/deploy/recommended.yaml

# Edit the file
# Modify the docker image URI with <accountid>.dkr.ecr.<region>.amazonaws.com/dso-eks-dashboard:ui
# and <accountid>.dkr.ecr.<region>.amazonaws.com/dso-eks-dashboard:scraper In both the deployment Image spec.
vi recommended.yaml

# Create the deployment
kubectl create -f recommended.yaml

### Verify your pod
kubectl get pods -n kubernetes-dashboard
```

> We need to keep repeating the `pull` , `tag` , and `push` steps every time we need to deploy anything on the EKS cluster.

