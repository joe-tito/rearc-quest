"""Renders architecture.png. Run from this directory: python architecture.py (needs `diagrams` and Graphviz)."""

import os
import subprocess

from diagrams import Cluster, Diagram, Edge
from diagrams.aws.compute import ECR, ElasticContainerServiceService, Fargate
from diagrams.aws.management import CloudwatchLogs
from diagrams.aws.network import ALB, Endpoint, InternetGateway, Route53HostedZone
from diagrams.aws.security import IAMRole
from diagrams.onprem.ci import GithubActions
from diagrams.onprem.client import Users
from diagrams.onprem.iac import Terraform
from diagrams.onprem.network import Internet

FONT = "DejaVu Sans"

# AWS Architecture Icons group styles
AWS_CLOUD = {"bgcolor": "white", "pencolor": "#232F3E", "penwidth": "2", "fontcolor": "#232F3E"}
REGION = {"bgcolor": "white", "pencolor": "#00A4A6", "style": "dashed", "fontcolor": "#00A4A6"}
VPC = {"bgcolor": "white", "pencolor": "#8C4FFF", "penwidth": "2", "fontcolor": "#8C4FFF"}
PUBLIC_SUBNET = {"bgcolor": "#F2F6E8", "pencolor": "#7AA116", "fontcolor": "#248814"}
PRIVATE_SUBNET = {"bgcolor": "#E6F6F7", "pencolor": "#00A4A6", "fontcolor": "#147EBA"}
ECS_GROUP = {"bgcolor": "#FDF0E6", "pencolor": "#ED7100", "style": "dashed", "fontcolor": "#ED7100"}
EXTERNAL = {"bgcolor": "#F7F7F7", "pencolor": "#7D8998", "style": "dashed", "fontcolor": "#232F3E"}


def group(label, style):
    return Cluster(label, graph_attr={**style, "fontname": FONT, "fontsize": "13", "margin": "18"})


with Diagram(
    "Rearc Quest on AWS (zoobl.com)",
    filename="architecture",
    outformat="dot",
    show=False,
    direction="LR",
    graph_attr={
        "fontname": FONT,
        "fontsize": "22",
        "labelloc": "t",
        "pad": "0.6",
        "nodesep": "0.7",
        "ranksep": "1.1",
        "splines": "spline",
        "compound": "true",
        "dpi": "150",
    },
    node_attr={"fontname": FONT, "fontsize": "12"},
    edge_attr={"fontname": FONT, "fontsize": "11", "color": "#545B64"},
):
    users = Users("Users")

    with group("Delivery (outside AWS)", EXTERNAL):
        github = GithubActions("GitHub Actions\ndeploy.yml")
        spacelift = Terraform("Spacelift\nTerraform runs")
        godaddy = Internet("GoDaddy registrar\nNS delegation")

    with group("AWS Cloud", AWS_CLOUD):
        dns = Route53HostedZone("Route 53\nzoobl.com")
        deploy_role = IAMRole("GitHub OIDC\ndeploy role")

        with group("Region: us-east-1", REGION):
            ecr = ECR("ECR\nrearc-project")
            logs = CloudwatchLogs("CloudWatch Logs")

            with group("VPC 10.0.0.0/16  (us-east-1a / 1b / 1c)", VPC):
                igw = InternetGateway("Internet gateway")

                with group("Public subnets", PUBLIC_SUBNET):
                    alb = ALB("Application Load Balancer\n:80 → 301 to :443\n:443 HTTPS (ACM cert, TLS 1.3/1.2)")

                s3_endpoint = Endpoint("S3 gateway endpoint\n(ECR image layers)")

                with group("Private subnets (no internet route)", PRIVATE_SUBNET):
                    with group("ECS cluster: rearc-project", ECS_GROUP):
                        service = ElasticContainerServiceService("ECS service\nrolling deploys,\ncircuit breaker")
                        task = Fargate(
                            "Fargate task\nnode + quest binaries :3000\n"
                            "non-root · read-only rootfs\nall caps dropped · no task role"
                        )
                    endpoints = Endpoint("Interface endpoints\necr.api · ecr.dkr · logs")

    users >> Edge(label="DNS lookup", style="dashed") >> dns
    godaddy >> Edge(label="name servers", style="dashed", color="#7D8998") >> dns
    users >> Edge(label="HTTPS", color="#147EBA", penwidth="2") >> igw
    igw >> Edge(color="#147EBA", penwidth="2") >> alb
    alb >> Edge(label="HTTP :3000\n(SG: from ALB only)", color="#147EBA", penwidth="2") >> task
    service >> Edge(style="dotted") >> task

    task >> Edge(label="egress :443 to\nendpoints only") >> endpoints
    task >> Edge(label=":443") >> s3_endpoint
    endpoints >> Edge(label="image pull") >> ecr
    endpoints >> Edge(label="logs") >> logs
    s3_endpoint >> Edge(label="layers") >> ecr

    github >> Edge(label="OIDC assume role", color="#DD344C") >> deploy_role
    deploy_role >> Edge(label="push :sha + :latest", color="#DD344C") >> ecr
    # lhead clips the arrow at the AWS Cloud boundary: Terraform provisions everything inside it
    spacelift >> Edge(label="terraform apply", style="dashed", color="#7B42BC", lhead="cluster_AWS Cloud") >> dns

# layout.gvpr edits dot's node and edge positions, so neato -n2 draws them as given
lifted = subprocess.run(
    ["gvpr", "-c", "-f", "layout.gvpr", "architecture.dot"], check=True, capture_output=True, text=True
).stdout
subprocess.run(["neato", "-n2", "-Tpng", "-o", "architecture.png"], input=lifted, check=True, capture_output=True, text=True)
os.remove("architecture.dot")
