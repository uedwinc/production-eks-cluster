# Planning your fully private EKS cluster

To setup an EKS cluster that can support a production workload, the following considerations need to be made, which will be covered in planning:

- `Networking`: Setting up VPC CNI and VPC endpoints. We use VPC CNI because it has wonderful IP address management with the IP address available within the VPC. This means even the Pods get the IP address of the subnet. VPC endpoints will be used for the private cluster, where the worker nodes sitting in the private subnet need to talk to the EKS cluster and other AWS services.

- `Node management and tenancy`: Suppose you have an application that needs a high `Graphics Processing Unit (GPU)` but the rest of the application doesn't need that. How can you isolate the application running from the GPU-based worker node or non-GPU-based worker node? You can use a node group and tag it. Using the node group tag, you can restrict an application to schedule in a specific node. You can use a namespace for the tenancy.

- `Authentication and authorization`: For authentication purposes, you can associate `IAM OpenID Connect (OIDC)` and for authorization, you can use `RBAC`. For service account permission, `IRSA` is recommended.

- `Security and policies`: It is highly recommended to implement network policies in which one Pod can be restricted to only talking to non-necessary Pods. We can leverage tools such as kubescape and kube-bench to get recommendations on the security vulnerabilities of the cluster.

- `Logging and observability`: You should enable control plane logging, which is written in the AWS CloudWatch service. The worker node logs can be exported via a Fluentd agent and passed to Kibana for visibility purposes. You can also leverage the AWS X-Ray service via App Mesh to get visibility of the service communication flow.

- `Design for failure`: You should always make sure that if the worker nodes go down, the application is still available by scheduling another worker node or creating a new worker node via an `Auto Scaling Group (ASG)`. You should always test the chaos engineering concept before rolling it out in production.

- `DR strategy/backup and restore`: This is one of the critical components and you should always keep a backup of the production cluster. You can leverage tools such as `Velero` to create a backup and restore.