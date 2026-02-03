# Automated EC2 remediation using Sumo Logic, AWS Lambda, and Terraform

## Overview

This project implements an automated remediation workflow for detecting and responding to sustained API latency issues.

The system monitors application logs using Sumo Logic. When a specific API endpoint shows sustained slow response times, an alert is triggered. That alert invokes an AWS Lambda function via a webhook. The Lambda function restarts a specified EC2 instance, logs the action, and sends a notification through Amazon SNS.

The complete infrastructure is provisioned using Terraform.

---

## High-Level Architecture

1. **Sumo Logic** analyzes application logs and detects latency issues.
2. A **Sumo Logic Monitor** triggers when the alert condition is met.
3. The monitor sends an HTTP POST request to an **AWS Lambda Function URL**.
4. **AWS Lambda** performs remediation by rebooting an EC2 instance.
5. Lambda publishes a notification to an **SNS topic**.
6. An **email subscription** receives the notification for visibility and verification.

---

## Architecture Diagram

<p align="center">
  <img src="assets/flow.png" alt="Automated EC2 Remediation Flow" width="800"/>
</p>

---

## Part 1: Sumo Logic – Log Query and Alerting

### Objective
Detect sustained latency for the `/api/data` endpoint and trigger an alert when:
- Response time exceeds **3 seconds**
- More than **5 occurrences**
- Within a **10-minute window**

### Key Design Decisions

- **Scoped Queries:**  
  Sumo Logic Monitors do not allow unscoped (star) queries. Therefore, logs are scoped using `_sourceCategory`, which is also a Sumo Logic best practice.

- **Sustained Detection:**  
  The alert evaluates logs every minute but looks back over a rolling 10-minute window. This avoids alerting on transient spikes and focuses on real performance degradation.

### Result
A Sumo Logic Monitor that reliably detects sustained latency issues and triggers a webhook only when action is required.

---

## Part 2: AWS - Automated Remediation

### Objective
Automatically remediate the detected issue by restarting an EC2 instance and notifying stakeholders.

### Steps followed

#### 1. EC2 Instance
- Created a basic EC2 instance using an Amazon Linux AMI.
- This instance serves as the remediation target.
- The instance ID is passed to Lambda via environment variables.

#### 2. SNS Topic and Subscription
- Created an SNS topic to publish remediation notifications.
- Added an email subscription to confirm notifications are delivered.
- Email is used for demonstration and verification purposes.

#### 3. AWS Lambda Function
- Created a Python-based Lambda function.
- Configured environment variables:
  - Target EC2 instance ID
  - SNS topic ARN
  - A `DRY_RUN` flag for safe testing

- The Lambda function:
  - Receives the webhook event from Sumo Logic
  - Logs the incoming event
  - Reboots the specified EC2 instance
  - Sends a clear, human-readable notification via SNS

#### 4. Lambda Function URL
- Enabled a Lambda Function URL to expose the function over HTTPS.
- This URL serves as the webhook endpoint for Sumo Logic.
- Authentication is disabled for simplicity in this assessment; in production, this would be secured.

#### 5. Sumo Logic Webhook Integration
- Configured the Sumo Logic Monitor to send a POST request to the Lambda Function URL.
- The webhook is triggered only after the monitor condition is met.
- The payload provides context only; all detection logic remains in Sumo Logic.

### Result
A fully automated remediation flow where alerts lead directly to corrective action and notification.

---

## Part 3: Terraform – Infrastructure as Code

### Objective
Provision and manage all AWS resources consistently using Terraform.

### Resources Managed by Terraform

- EC2 instance (remediation target)
- SNS topic and email subscription
- IAM role and policies for Lambda
- AWS Lambda function
- Lambda Function URL

---

## Testing and Validation

- Webhook delivery is verified through Sumo Logic monitor history.
- Lambda invocation is confirmed via CloudWatch logs and metrics.
- EC2 reboot activity is visible in the EC2 console.
- SNS email notifications confirm successful remediation execution.

---

## Conclusion

This project demonstrates an end-to-end automated remediation pipeline that integrates log analytics, alerting, serverless automation, and infrastructure as code.
