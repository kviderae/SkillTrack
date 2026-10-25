# Run last year's SkillTrack

Status: instructions for the inherited app. One shared AWS account is already deployed. This is not the host decision for the new app.

| | |
| --- | --- |
| Account | `795505184910` |
| Region | `us-east-2` |
| Stack | `SkillTrackBackend` |
| Tables | `SkillTrackTable`, `SkillTrackTokenTable` |

Each person uses this account and runs `aws configure`. Do not create a second account or a second stack. The table names are fixed, so another copy in this account collides. Do not run `sam delete`. That removes the API, the functions, both tables, and Cognito for everyone.

## 1. Python 3.13 virtual environment

Deploying this backend requires the SAM CLI. Install it in the same virtual environment as Python 3.13. It does not need a separate install outside that environment.

Install [uv](https://docs.astral.sh/uv/) and clone https://github.com/OHSU-SkillTrack/OHSU-SkillTrack.git. From the clone:

```bash
uv venv --python 3.13 .venv
source .venv/bin/activate
python --version
uv pip install awscli aws-sam-cli
sam --version
```

`python --version` must print Python 3.13. `sam --version` must print a SAM CLI version. `aws` and `sam` are both inside this virtual environment. Open a new terminal and run `source .venv/bin/activate` again before either command. `sam build` and `sam deploy` fail if this environment is not active.

## 2. Point the CLI at the shared account

Kyohei sends the access key privately. It is not a console password. Do not commit it, and do not paste it into chat or git.

If this computer has no other AWS account:

```bash
aws configure
```

If it already has another account, keep that account on the default profile:

```bash
aws configure --profile school
```

Region: `us-east-2`. Output format: `json`.

Confirm the account before `sam deploy` or `sam delete`:

```bash
aws sts get-caller-identity --profile school
```

Omit `--profile school` when the key is on the default profile. The account must be `795505184910`. If it is any other account, stop.

## 3. Fix `template.yaml`

File: `Backend/SkillTrackBackend/template.yaml`.

The cloned file defines `SkillTrackTokenTable` twice. Keep the first block. Its key is capital `Token`:

```yaml
  SkillTrackTokenTable:
    Type: AWS::DynamoDB::Table
    Properties:
      TableName: SkillTrackTokenTable
      AttributeDefinitions:
        - AttributeName: Token
          AttributeType: S
      KeySchema:
        - AttributeName: Token
          KeyType: HASH
      BillingMode: PROVISIONED
      ProvisionedThroughput:
        ReadCapacityUnits: 1
        WriteCapacityUnits: 1
```

Delete the second `SkillTrackTokenTable` block. It sits just below the first one, before the endpoint section, and its key is lowercase `token`. PyYAML keeps the last block, so a deploy of the cloned file creates the key `token`.

`FetchUserToken/app.py` and `TokenToEmail/app.py` read and write `Token`. The live table in the shared account uses `Token`. Leave every other resource in the file as it is.

## 4. Build and deploy

The stack is already created. Run this only to update that same stack, and only one person at a time. From `Backend/SkillTrackBackend`, with the virtual environment active:

```bash
AWS_PROFILE=school sam build
AWS_PROFILE=school sam deploy
```

Omit `AWS_PROFILE=school` when the key is on the default profile. Run both commands from `Backend/SkillTrackBackend`, not from the repository root.

`samconfig.toml` sets the stack name, `us-east-2`, and `CAPABILITY_IAM`. The changeset must say `SkillTrackBackend` and `us-east-2`, and the caller must be account `795505184910`. Type `y` only for that update.

The upload bucket `aws-sam-cli-managed-default` already exists. If `sam deploy` stops because that stack is `REVIEW_IN_PROGRESS`, stop and do not create another stack.

## 5. Fix the frontend `src`

Install Node.js. The frontend folder is `Frontend/SkillTrackFrontend`. The old README points at `Backend/SkillTrackFrontend`; that path does not exist.

```bash
cd Frontend/SkillTrackFrontend
npm i
```

`src/constants/example-api.ts` stays as the example. Create `src/constants/api.ts`. This file is gitignored.

```ts
export const BASE_URL = 'https://j2l3yz85ih.execute-api.us-east-2.amazonaws.com/Prod';
```

Create `src/amplifyconfiguration.json`. This file is gitignored. Do not add an `oauth` block.

```json
{
  "aws_project_region": "us-east-2",
  "aws_cognito_region": "us-east-2",
  "aws_user_pools_id": "us-east-2_HNwUvAPR1",
  "aws_user_pools_web_client_id": "4m9gisd8sjl0ivu5ut21fbrvk8",
  "aws_cognito_username_attributes": ["EMAIL"],
  "aws_cognito_social_providers": [],
  "aws_cognito_signup_attributes": [],
  "aws_cognito_mfa_configuration": "OFF",
  "aws_cognito_mfa_types": [],
  "aws_cognito_password_protection_settings": {
    "passwordPolicyMinLength": 8,
    "passwordPolicyCharacters": []
  },
  "aws_cognito_verification_mechanisms": []
}
```

Do not commit `api.ts` or `amplifyconfiguration.json`.

## 6. Start the app

From `Frontend/SkillTrackFrontend`:

```bash
npx expo start
```

Open the localhost URL in a browser. Stop Expo with Ctrl+C. After changing either `src` file, stop Expo, start it again, and reload the browser.

One admin account already exists. Kyohei will send that email and password separately. Use that login for the shared check. Do not create another admin, and do not write the password into git or this file. Adding a user in the console does not require `sam build`.

If login succeeds and the next screen says `Error. Can't fetch data`, the DynamoDB id does not match Cognito. `FetchUserData` reads `USER#` plus the Cognito email. In `SkillTrackTable`, the item id must be exactly `USER#name@example.com`. The id cannot be edited. Delete the item and create it again:

```json
{
  "ID": {"S": "USER#name@example.com"},
  "Courses": {"M": {}},
  "FirstName": {"S": "First"},
  "LastName": {"S": "Last"},
  "Roles": {"SS": ["Admin"]}
}
```

`Roles` is `Student`, `Teacher`, or `Admin`. The address must match the Cognito email.
