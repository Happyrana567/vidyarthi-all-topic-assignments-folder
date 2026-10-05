# AWS_35 - Happy Rana

Branch: `Happyrana567` · Region: `us-east-1`

| Assignment | Status | Documentation |
|---|---|---|
| 1 | Implementation and evidence complete | [Assignment 1](assignment1/README.md) |
| 2 | Mandatory Recreate and Rolling complete; Canary additionally verified | [Assignment 2](assignment2/README.md) |
| 3 | Manual deployment, four scaling tests, recovery, routing, IAM/S3 and utility completed | [Assignment 3](assignment3/README.md) |

Each assignment has one README using the supplied template, a separate assignment question file, implementation files, raw evidence and its own inspected screenshots (8, 8 and 11 respectively). Screenshots are linked rather than embedded. Infrastructure was created with AWS CLI; Python helpers invoke CLI commands. Terraform was not used.

Further optional Blue-Green work was stopped as requested. The deployment utility's release/image paths were plan-tested and its live skip-matching rollback was verified; version-changing upgrade and rollback were verified manually.
