import json
import boto3
import os
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ec2 = boto3.client("ec2")
sns = boto3.client("sns")

INSTANCE_ID = os.environ.get("INSTANCE_ID")
SNS_TOPIC_ARN = os.environ.get("SNS_TOPIC_ARN")
DRY_RUN = os.environ.get("DRY_RUN")

def lambda_handler(event, context):
    # TODO implement
    logger.info("received alert event")
    logger.info(json.dumps(event))

    message = {
        "instance_id": INSTANCE_ID,
        "dry_run": DRY_RUN,
        "event": event
    }

    if DRY_RUN:
        logger.info(f"DRY_RUN enabled. Skipping reboot of {INSTANCE_ID}")
        action = "DRY_RUN: reboot skipped"
    else:
        logger.info(f"Rebooting EC2 instance {INSTANCE_ID}")
        ec2.reboot_instances(InstanceIds=[INSTANCE_ID])
        action = "EC2 reboot initiated"

    message = (
    "Terraform - EC2 Remediation Triggered\n\n"
    "reason:\n"
    "more than 5 requests to /api/data exceeded 3 seconds "
    "within a 10-minute window.\n\n"
    f"EC2 Instance ID: {INSTANCE_ID}\n"
    f"action Taken: {'EC2 reboot initiated'}\n\n"
    "source: Sumo Logic latency monitor"
)

    sns.publish(
        TopicArn=SNS_TOPIC_ARN,
        Subject="EC2 remediation alert",
        Message=message
    )

    return {
        "statusCode": 200,
        "body": json.dumps(message)
    }