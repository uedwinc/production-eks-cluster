# Creating the EKS cluster

## VPC, subnet, and endpoint creation

You need to create a VPC, three private subnets, and one public subnet. The three private subnets will be dedicated to the EKS-managed worker node. 

## Bastion server

We will spin up a bastion server in the public subnet to connect to the private EKS cluster endpoint.

## The EKS cluster

> We have created a bastion server first because we will be needing its private IP to whitelist in the control plane security group so that we can access the EKS cluster via the bastion server.

Now, we'll create a private EKS cluster