# **RFC-001: Deployment Topology and Hosting Strategy for SkillTrack**

| Field | Value |
| ----- | :---: |
| Author | Isaac Hutchison |
| Date | 10-25-2026 |
| Status | Rejected |
| Decision Date | 12-1-2026 |
| Deciders | Team |
| Superseded by | N/A |

## **1\. Problem and Context**

SkillTrack is a mobile application being developed with the OHSU Simulation Lab to help nursing students track clinical skills, record completed skills, and receive verification from instructors. The application is intended to support iOS, Android, and hopefully desktop devices.

The previous year's application used Amazon Web Services (AWS) for its backend. Our team is continuing development while redesigning the database, which raises the question of whether we should maintain, modify, or rebuild the existing deployment infrastructure.

This decision matters because the backend must securely store student records, support the new database, and remain manageable for future development teams. Since SkillTrack is intended to be free to use, minimizing the hosting cost is also important. 

A security breach would also be a major concern, as unauthorized access could expose student records or allow skill completion information to be modified. Protecting student information and maintaining the integrity of verification records are therefore important factors in selecting the hosting infrastructure.

If we delay this decision, we risk discovering compatibility or deployment problems later in development. Changing infrastructure after release could also require additional configuration, testing, and data migration.

## **2\. Options Considered**

### **Option 1: Maintain the Existing AWS Deployment**

The first option is to continue using the previous team's AWS infrastructure with minimal changes.

This would reduce initial setup time and allow us to focus on application development. However, the existing infrastructure may not fully support the redesigned database. We would also need to review its security settings, documentation, and operating costs.

Although this option requires the least immediate effort, it could create more work later if the infrastructure needs significant modifications.

### **Option 2: Modernize the Existing AWS Deployment**

The second option is to continue using AWS while updating the existing infrastructure to support the redesigned database and current application requirements.

This would involve keeping compatible services and replacing outdated or unnecessary components. We could also consider managed or serverless AWS services, such as Lambda and API Gateway, if they fit the application's needs.

AWS Lambda uses a pay-per-use model, which may help reduce costs for an application with relatively low traffic \[2\].

This approach would preserve useful previous work while improving maintainability and compatibility. However, updating the infrastructure would still require configuration changes, integration testing, and documentation.

### **Option 3: Rebuild the AWS Deployment**

The third option is to create a new AWS deployment designed specifically for the updated application and database.

This would give the team greater flexibility to select appropriate services and establish a cleaner deployment process. It could also eliminate unnecessary dependencies on the previous implementation.

However, rebuilding would require more development time, setup, and testing. Given our limited capstone timeline, this could take resources away from developing and improving application features.

### **Option 4: Move to a Non-AWS Hosting Provider** 

The fourth option is to migrate SkillTrack to a different hosting provider, such as Google Cloud or Firebase.

A different provider may offer lower operating costs, simpler deployment tools, or better compatibility with the redesigned database. However, migrating away from AWS would require additional development time, configuration changes, and testing. The team would also need to consider new dependencies and whether OHSU permits the use of another hosting provider.

This option would be worth considering if the existing AWS infrastructure proves too expensive, difficult to maintain, or incompatible with the redesigned application.

## **3\. Analysis**

The main factors in this decision are cost, database compatibility, security, maintainability, and reliability.

**Cost:** Since SkillTrack is intended to be free, keeping hosting cost low is a priority. AWS provides free usage allowances for certain services, but these are subject to eligibility and usage limits \[1\]. Maintaining the existing deployment could reduce development effort, although its operating costs are currently unknown. Modernizing may allow us to remove unnecessary services and reduce ongoing expenses. Rebuilding could also provide an efficient architecture but would require more initial work.

**Database compatibility:** Our team is redesigning the database, so the deployment must support the updated structure and backend operations. Maintaining the existing infrastructure would be simplest if it is already compatible. Modernizing would allow us to retain useful components while changing those affected by the redesign. Rebuilding provides the most flexibility but requires additional integration work.

**Security:** SkillTrack will store student progress and instructor verification records. All three options require secure authentication, authorization, and database access. Keeping the existing deployment would require reviewing its current permissions, while modernizing or rebuilding would allow us to update security configurations. However, any infrastructure changes could also introduce new vulnerabilities.

**Maintainability:** Future capstone teams or OHSU IT if it’s released may need to maintain SkillTrack after our team graduates. Reusing the existing infrastructure could save time but may preserve undocumented configurations. Modernizing provides an opportunity to improve documentation and simplify deployment without replacing everything. Rebuilding could create a cleaner system, but it would require more development effort.

**Reliability:** SkillTrack must reliably save and retrieve skill records. Managed AWS services could reduce server maintenance, but performance depends on the selected architecture and usage patterns \[2\]. We currently lack verified performance measurements, so reliability must be evaluated through testing rather than assumptions.

**Alternative hosting providers:** Moving away from AWS could provide different pricing structures and deployment tools. However, switching providers would require additional migration work and could introduce compatibility issues with the existing backend. Since SkillTrack already has an AWS-based implementation, changing providers may not provide enough benefit to justify the additional development effort unless the infrastructure audit identifies significant limitations.

Overall, maintaining the existing infrastructure offers the lowest immediate effort, while rebuilding or switching providers offers greater flexibility at the cost of additional development work. Modernizing appears to provide the best balance between development effort, compatibility, and long-term maintenance.

## **4\. Recommendation and Verification Plan**

I recommend modernizing the existing AWS deployment while retaining compatible infrastructure. This approach allows us to reuse previous work while making changes needed for the redesigned database. It also avoids the additional workload of rebuilding the entire backend. Before finalizing the decision, the team should inspect the existing AWS configuration and confirm that the proposed architecture meets the partner's requirements.

Before implementing the recommendation, the team should conduct an audit of the existing AWS infrastructure. The audit should identify the services currently in use, review security configurations and access permissions, evaluate compatibility with the redesigned database, and determine which components need to be updated or replaced. The team should also confirm that OHSU permits continued use of the inherited infrastructure.

The recommendation will be evaluated using the following criteria:

1. **Deployment:** Successfully deploy the updated backend to a staging environment using documented steps.  
2. **Database:** Confirm that test skill records can be created, retrieved, and updated correctly.  
3. **Security:** Verify that students cannot approve their own skills and unauthorized users cannot modify records.  
4. **Reliability:** Test repeated database operations and confirm that failures do not corrupt stored data.  
5. **Cost:** Estimate monthly AWS expenses, including costs after free usage allowances expire.  
6. **Maintainability:** Have another team member reproduce the deployment using the documentation.  
7. **Recovery:** Demonstrate that a failed deployment can be rolled back and test data can be restored.  
8. **Security testing:** Verify that stored and transmitted data are encrypted, sensitive credentials are not exposed, and unauthorized API requests are rejected. Review AWS access permissions to ensure that users and services have only the permissions necessary for their intended operations. Any critical security vulnerability should prevent deployment until it is resolved.

If modernization requires extensive changes or proves incompatible with the redesigned database, the team should reconsider rebuilding the deployment.

## **5\. Constraints**

Several constraints affect this decision.

First, SkillTrack is intended to be free to use, so hosting costs should remain as low as practical. AWS Free Tier eligibility must be verified, since not all services or accounts qualify for ongoing free usage \[1\].

Second, the application will store student progress and instructor verification information. The team must protect this information through appropriate authentication, authorization, and access controls. Any additional data privacy requirements should be confirmed with OHSU.

Third, the team must verify that it has permission to reuse and modify the previous year's infrastructure and code. Relevant software licenses and intellectual property requirements must also be respected. Permission to reuse the inherited AWS infrastructure must be confirmed before implementation. If the team cannot access or modify the existing resources, maintaining or modernizing the deployment would no longer be viable, and a new deployment would need to be considered.

Finally, partner-confidential information, credentials, and real student records must not be included in public documentation or shared with AI tools without authorization.

## **6\. Delegation and Validation**

AI assistance was used to organize this RFC, research general AWS hosting approaches, and draft the initial technical comparison. The generated material was reviewed against the project information currently available, including the previous use of AWS and the planned database redesign.

The proposed architecture has not yet been tested against the inherited AWS environment. Before implementation, I plan to inspect the repository and configuration files, verify technical claims using official AWS documentation, and review the options with my teammates.

Any AI-generated deployment code or configuration should be manually reviewed and tested in a separate environment before being used in production. Validation should include database operations, access permissions, deployment reliability, and recovery procedures.

The final recommendation will depend on these checks rather than relying solely on AI-generated analysis.

## **Decision**

**Status: Proposed**

The preliminary recommendation is to modernize the existing AWS deployment while retaining compatible services.

This decision remains open until the team reviews the inherited infrastructure, confirms partner requirements, and verifies that modernization can support the redesigned database at an acceptable cost.

## **References**

\[1\] Amazon Web Services. *AWS Free Tier.* Accessed October 24th, 2026  
[https\://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier.html](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier.html)

\[2\] Amazon Web Services. *AWS Fargate or AWS Lambda?* Accessed October 24th, 2026  
[https\://docs.aws.amazon.com/decision-guides/latest/decision-guides/fargate-or-lambda.html](https://docs.aws.amazon.com/decision-guides/latest/decision-guides/fargate-or-lambda.html)

\[3\] Oregon State University CS Capstone. *Architecture Decision Record Guide.* Accessed October 24th, 2026  
[https\://capstone.alexulbrich.com/guides/adr/](https://capstone.alexulbrich.com/guides/adr/)

