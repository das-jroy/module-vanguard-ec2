import os
import boto3
import pytest
from infraweave import Deployment, Ec2

# Test configuration
module_version = os.environ.get("MODULE_VERSION", "dev")
run_id = os.environ.get("GITHUB_SHA", "local")[0:6]
aws_region = os.environ.get("AWS_REGION", "us-east-1")
environment = os.environ.get("TEST_ENVIRONMENT", "dev")

class TestEc2Module:
    """Integration tests for EC2 module"""
    
    def setup_class(self):
        """Setup test class with AWS clients"""
        self.ec2_client = boto3.client('ec2', region_name=aws_region)
        self.iam_client = boto3.client('iam', region_name=aws_region)
        self.cloudwatch_client = boto3.client('cloudwatch', region_name=aws_region)
        
    def test_basic_ec2_deployment(self):
        """Test basic EC2 instance deployment"""
        
        # Get the latest Amazon Linux 2 AMI
        ami_response = self.ec2_client.describe_images(
            Owners=['amazon'],
            Filters=[
                {'Name': 'name', 'Values': ['amzn2-ami-hvm-*']},
                {'Name': 'architecture', 'Values': ['x86_64']},
                {'Name': 'state', 'Values': ['available']}
            ]
        )
        ami_id = sorted(ami_response['Images'], key=lambda x: x['CreationDate'])[-1]['ImageId']
        
        # Create deployment
        module = Ec2(
            version=module_version,
            track="dev"
        )
        
        deploy = Deployment(
            name=f"test-ec2-basic-{run_id}",
            namespace=f"module-tests/ec2",
            module=module,
            region=aws_region,
        )
        
        with deploy:
            deploy.set_variables(
                name=f"test-ec2-basic-{run_id}",
                environment=environment,
                ami_id=ami_id,
                vpc_name="default",  # Use default VPC for testing
                enable_ssh=True,
                ssh_cidr_blocks=["10.0.0.0/8"],
                enable_cloudwatch_alarms=True,
                tags={
                    "TestRun": run_id,
                    "TestType": "basic"
                }
            )
            
            # Apply the deployment
            result = deploy.apply()
            
            # Validate deployment
            assert result.success, f"Deployment failed: {result.error}"
            
            # Get outputs
            outputs = deploy.get_outputs()
            instance_id = outputs['instance_id']
            
            # Validate EC2 instance
            instances = self.ec2_client.describe_instances(
                InstanceIds=[instance_id]
            )
            
            instance = instances['Reservations'][0]['Instances'][0]
            assert instance['State']['Name'] in ['pending', 'running']
            assert instance['ImageId'] == ami_id
            
            # Validate tags
            tags = {tag['Key']: tag['Value'] for tag in instance['Tags']}
            assert tags['Name'] == f"test-ec2-basic-{run_id}"
            assert tags['Environment'] == environment
            assert tags['ManagedBy'] == "Terraform"
            assert tags['TestRun'] == run_id
            
            # Validate security group
            if outputs.get('security_group_id'):
                sg_response = self.ec2_client.describe_security_groups(
                    GroupIds=[outputs['security_group_id']]
                )
                sg = sg_response['SecurityGroups'][0]
                
                # Check SSH rule exists
                ssh_rules = [rule for rule in sg['IpPermissions'] 
                           if rule.get('FromPort') == 22 and rule.get('ToPort') == 22]
                assert len(ssh_rules) > 0, "SSH rule not found in security group"
            
            # Validate IAM role
            if outputs.get('iam_role_name'):
                role_response = self.iam_client.get_role(
                    RoleName=outputs['iam_role_name']
                )
                assert role_response['Role']['RoleName'] == outputs['iam_role_name']
    
    def test_production_ec2_deployment(self):
        """Test production EC2 instance with additional features"""
        
        # Get the latest Amazon Linux 2 AMI
        ami_response = self.ec2_client.describe_images(
            Owners=['amazon'],
            Filters=[
                {'Name': 'name', 'Values': ['amzn2-ami-hvm-*']},
                {'Name': 'architecture', 'Values': ['x86_64']},
                {'Name': 'state', 'Values': ['available']}
            ]
        )
        ami_id = sorted(ami_response['Images'], key=lambda x: x['CreationDate'])[-1]['ImageId']
        
        # Create deployment
        module = Ec2(
            version=module_version,
            track="dev"
        )
        
        deploy = Deployment(
            name=f"test-ec2-prod-{run_id}",
            namespace=f"module-tests/ec2",
            module=module,
            region=aws_region,
        )
        
        with deploy:
            deploy.set_variables(
                name=f"test-ec2-prod-{run_id}",
                environment="prod",
                ami_id=ami_id,
                vpc_name="default",
                instance_type="t3.small",  # Use small for testing
                root_volume_size=30,
                enable_ebs_encryption=True,
                enable_cloudwatch_alarms=True,
                detailed_monitoring=True,
                ebs_volumes=[
                    {
                        "device_name": "/dev/sdf",
                        "volume_type": "gp3",
                        "volume_size": 10,
                        "delete_on_termination": True
                    }
                ],
                tags={
                    "TestRun": run_id,
                    "TestType": "production"
                }
            )
            
            # Apply the deployment
            result = deploy.apply()
            
            # Validate deployment
            assert result.success, f"Deployment failed: {result.error}"
            
            # Get outputs
            outputs = deploy.get_outputs()
            instance_id = outputs['instance_id']
            
            # Validate EC2 instance
            instances = self.ec2_client.describe_instances(
                InstanceIds=[instance_id]
            )
            
            instance = instances['Reservations'][0]['Instances'][0]
            assert instance['State']['Name'] in ['pending', 'running']
            assert instance['InstanceType'] == 't3.small'
            assert instance['Monitoring']['State'] == 'enabled'  # Detailed monitoring
            
            # Validate EBS encryption
            volume_ids = [vol['Ebs']['VolumeId'] for vol in instance['BlockDeviceMappings']]
            volumes = self.ec2_client.describe_volumes(VolumeIds=volume_ids)
            
            for volume in volumes['Volumes']:
                assert volume['Encrypted'], f"Volume {volume['VolumeId']} is not encrypted"
            
            # Validate additional EBS volume
            ebs_volumes = [vol for vol in instance['BlockDeviceMappings'] 
                          if vol['DeviceName'] == '/dev/sdf']
            assert len(ebs_volumes) == 1, "Additional EBS volume not found"
            
            # Validate CloudWatch alarms
            if outputs.get('cloudwatch_cpu_alarm_arn'):
                alarm_name = outputs['cloudwatch_cpu_alarm_arn'].split(':')[-1]
                alarms = self.cloudwatch_client.describe_alarms(
                    AlarmNames=[alarm_name]
                )
                assert len(alarms['MetricAlarms']) == 1
                assert alarms['MetricAlarms'][0]['MetricName'] == 'CPUUtilization'

if __name__ == "__main__":
    pytest.main([__file__, "-v"])
