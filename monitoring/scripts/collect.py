#!/usr/bin/env python3
"""Collect AWS security and health snapshots, publish aggregate metrics and alerts."""
import json
import os
from datetime import datetime, timezone
from pathlib import Path
import boto3
from botocore.exceptions import ClientError

REGION = os.getenv('AWS_REGION', 'us-east-1')
ENV = os.getenv('ENVIRONMENT', 'dev')
SCOPE = os.getenv('MONITORING_SCOPE', 'all')
CLUSTER = os.getenv('EKS_CLUSTER_NAME', '')
TOPIC = os.getenv('SECURITY_SNS_TOPIC_ARN', '')
OUT = Path('reports')
OUT.mkdir(exist_ok=True)
errors = []
summary = {'environment': ENV, 'region': REGION, 'timestamp': datetime.now(timezone.utc).isoformat(), 'scope': SCOPE}

def client(service):
    return boto3.client(service, region_name=REGION)

def save(name, data):
    p = OUT / name
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(data, indent=2, default=str))

def attempt(name, fn):
    try:
        return fn()
    except ClientError as exc:
        msg = f'{name}: {exc.response["Error"].get("Code", "AWS error")}: {exc.response["Error"].get("Message", "")}'
        errors.append(msg)
        print('ERROR:', msg)
        return None

def guardduty():
    gd = client('guardduty')
    ids = gd.list_detectors().get('DetectorIds', [])
    found = []
    for detector in ids:
        paginator = gd.get_paginator('list_findings')
        for page in paginator.paginate(DetectorId=detector, FindingCriteria={'Criterion': {'service.archived': {'Eq': ['false']}}}):
            finding_ids = page.get('FindingIds', [])
            for i in range(0, len(finding_ids), 50):
                found.extend(gd.get_findings(DetectorId=detector, FindingIds=finding_ids[i:i+50]).get('Findings', []))
    save('security/guardduty.json', found)
    return found

def securityhub():
    sh = client('securityhub')
    findings = []
    for page in sh.get_paginator('get_findings').paginate(Filters={'RecordState': [{'Value': 'ACTIVE', 'Comparison': 'EQUALS'}]}, MaxResults=100):
        findings.extend(page.get('Findings', []))
    save('security/securityhub.json', findings)
    return findings

def cloudtrail():
    ct = client('cloudtrail')
    events = ct.lookup_events(MaxResults=50).get('Events', [])
    save('security/cloudtrail.json', events)

def security_groups():
    ec2 = client('ec2')
    groups = []
    for page in ec2.get_paginator('describe_security_groups').paginate(Filters=[{'Name': 'tag:Environment', 'Values': [ENV]}]):
        groups.extend(page.get('SecurityGroups', []))
    save('security/security-groups.json', groups)

def observability():
    cw = client('cloudwatch')
    alarms = []
    for page in cw.get_paginator('describe_alarms').paginate(StateValue='ALARM'):
        alarms.extend(page.get('MetricAlarms', []))
        alarms.extend(page.get('CompositeAlarms', []))
    save('observability/cloudwatch-alarms.json', alarms)
    summary['cloudwatch_alarms'] = len(alarms)
    if CLUSTER:
        eks = client('eks')
        cluster = eks.describe_cluster(name=CLUSTER)['cluster']
        save('observability/eks-cluster.json', {'name': cluster['name'], 'status': cluster['status'], 'version': cluster['version'], 'health': cluster.get('health', {})})
        nodegroups = eks.list_nodegroups(clusterName=CLUSTER).get('nodegroups', [])
        save('observability/eks-nodegroups.json', nodegroups)
        summary['eks_cluster_active'] = 1 if cluster['status'] == 'ACTIVE' else 0

def severity(gd_findings, sh_findings):
    records = {}
    for f in gd_findings:
        n = float(f.get('Severity', 0))
        level = 'CRITICAL' if n >= 9 else 'HIGH' if n >= 7 else 'MEDIUM' if n >= 4 else 'LOW'
        records[('GuardDuty', f.get('Id'))] = {'source': 'GuardDuty', 'id': f.get('Id'), 'title': f.get('Title'), 'level': level}
    for f in sh_findings:
        # Security Hub may aggregate GuardDuty findings; avoid counting both copies.
        if f.get('ProductName', '').lower() == 'guardduty':
            continue
        level = f.get('Severity', {}).get('Label', 'INFORMATIONAL').upper()
        if level not in ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'INFORMATIONAL'):
            level = 'INFORMATIONAL'
        records[('SecurityHub', f.get('Id'))] = {'source': 'SecurityHub', 'id': f.get('Id'), 'title': f.get('Title'), 'level': level}
    counts = {k: sum(x['level'] == k for x in records.values()) for k in ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'INFORMATIONAL')}
    save('security/severity.json', {'counts': counts, 'findings': list(records.values())})
    summary['severity'] = counts
    return counts

def metrics(counts):
    cw = client('cloudwatch')
    dimensions = [{'Name': 'Environment', 'Value': ENV}]
    metric_data = [{'MetricName': 'SecurityFindings' + level.title(), 'Dimensions': dimensions, 'Value': count, 'Unit': 'Count'} for level, count in counts.items()]
    if 'cloudwatch_alarms' in summary:
        metric_data.append({'MetricName': 'ActiveCloudWatchAlarms', 'Dimensions': dimensions, 'Value': summary['cloudwatch_alarms'], 'Unit': 'Count'})
    if 'eks_cluster_active' in summary:
        metric_data.append({'MetricName': 'EKSClusterActive', 'Dimensions': dimensions, 'Value': summary['eks_cluster_active'], 'Unit': 'Count'})
    cw.put_metric_data(Namespace='IronCrustPizza/Monitoring', MetricData=metric_data)

def notify(counts):
    if counts['CRITICAL'] + counts['HIGH'] == 0:
        return
    if not TOPIC:
        print('SNS topic not configured; no notification sent')
        return
    # Scheduled snapshots can repeat alerts for unresolved findings.
    client('sns').publish(TopicArn=TOPIC, Subject=f'Iron Crust Pizza {ENV} security findings', Message=json.dumps({'environment': ENV, 'counts': counts}, indent=2))

if SCOPE in ('all', 'security'):
    gd = attempt('GuardDuty', guardduty)
    sh = attempt('Security Hub', securityhub)
    attempt('CloudTrail', cloudtrail)
    attempt('Security groups', security_groups)
    if gd is not None and sh is not None:
        counts = severity(gd, sh)
        attempt('CloudWatch metrics', lambda: metrics(counts))
        attempt('SNS notification', lambda: notify(counts))
    else:
        errors.append('Security findings incomplete: severity metrics and alerts skipped')
if SCOPE in ('all', 'observability'):
    attempt('Observability', observability)
    # Publish health metrics only when security scope was not also requested.
    if SCOPE == 'observability' and ('cloudwatch_alarms' in summary or 'eks_cluster_active' in summary):
        attempt('CloudWatch metrics', lambda: metrics({}))
summary['errors'] = errors
save('summary.json', summary)
with (OUT / 'summary.md').open('w') as f:
    f.write('# Iron Crust Pizza: Security and Observability\n\n')
    f.write('```json\n' + json.dumps(summary, indent=2) + '\n```\n')
print(json.dumps(summary, indent=2))
if errors:
    raise SystemExit(1)
