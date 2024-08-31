# Creating the EKS cluster

## VPC, subnet, and endpoint creation

You need to create a VPC, three private subnets, and one public subnet. The three private subnets will be dedicated to the EKS-managed worker node. 

## Bastion server

We will spin up a bastion server in the public subnet to connect to the private EKS cluster endpoint.

## The EKS cluster

> We have created a bastion server first because we will be needing its private IP to whitelist in the control plane security group so that we can access the EKS cluster via the bastion server.

Now, we'll create a private EKS cluster

## Verifying the cluster access

Access the private EKS cluster via the bastion server:

1. Log in to the bastion server (ssh) and then install the necessary command-line binaries:

```sh
chmod 400 dso-eks-servkey.pem

ssh -i dso-eks-servkey.pem ubuntu@<PublicIP of Server>

apt update

### Install kubectl binary via which you can interact with kubernetes cluster
https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/
kubectl version

### Install docker cli to download the docker image and push it to ECR
https://docs.docker.com/engine/install/ubuntu/
sudo usermod -aG docker $USER

### CTRL+D to logout and ssh again

### Verify the installation of docker
docker ps -a
```

2. Now generate the IAM user credentials (access key and secret) and then configure them in the bastion server. Make sure you use the same user credentials with which you created the EKS cluster:

```sh
aws configure

Access_key: <Your Access Key>
Secret_key:<Your Secret Key>
Region: us-east-1
Output: text
```

3. Now you can fetch the kubeconfig file, which is like an authentication file to the EKS cluster, via the following command and access the cluster:

```sh
aws eks --region us-east-1 update-kubeconfig --name dso-eks-cluster
# You can find the auth file in $USER/.kube/config

# To see the connected worker nodes
kubectl get nodes
```

So far, we have created a fully private EKS cluster. Still, there are a lot of things required to make it ready to deploy an application. Next, we will deploy some add-ons that will help the EKS cluster to be fault-tolerant.