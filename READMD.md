## Tech used
- GitHub for VCS
- Spacelift.io for tf state and running tf
- Built using Cursor and Claude Opus 5.5 High
- GoDaddy to use zoobl.com as dns name

## Things I would do differently
- Separate infrastructure into it's own git repo for isolation
- Setup separate github oidc authentication instead of reusing one i already have setup



## Promps run
- Build a dockerfile to run from the latest node image available. It should copy in the src and bin directories into the images. Analyze 000.js to determine where files should be placed on the image so they can be executed properly at runtime. 
- In networking.tf file, use the AWS VPC TF module to create a new network for this project. We will be load balancing the app, so need to configure at least 2 private/public subnets. In main.tf file, use the AWS Lambda TF module to create a new lambda function running node. Place the lambda in the private subnet. In networking.tf, using the AWS ALB TF module, create a new application load balancer in the public subnet that routes to the internal lambda function. The load balancer should be https. 
- Update the dns records to use the domain zoobl.com to front the lambda. I will point the nameservers of this domain from godaddy to route53
- Add an ecr.tf and create an elastic container registry where we can store and pull images for this lambda service.
- Create a GitHub action called deploy.yml. When new work is commited to main, this action should trigger. It should build the docker image, connect to AWS and push the image to ECR, then use that image to deploy the lambda function. 
