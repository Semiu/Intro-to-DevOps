### Intro
Terraform is for provisioning infrastructure, while tools like Ansible, Chef, Puppet are for installation and configuration of the software.
Terraform works well with software automation tools like Ansible, anyway. Jenkins is used in automating the orchestration of building, testing and deploying software. 

###  General Notes
 - Data sources can be defined and reused in another resource by using the dot`[.]` operation as access pointer. For example, `data.ami_virtual.ubuntu.id` is pointing to a data map defined, named `data` and with `ami_virtual` and `ubuntu` as identifiers.
 - [Terraform registry](https://registry.terraform.io/) is a resource for samples of this data sources. There is also [Terrafrom HashiCorp developer note](https://developer.hashicorp.com/terraform/intro) for documentation and learning resources on Terraform. 
 - The TF built-in functions like `file`, `join`, etc. are enumerated in the documentation. The core functions are into three broad types - numeric, string, and type conversions
 - The provider section of the Terraform's registry, among others, extensively describe the resource templates and the attribute reference. There are resource names, resource types, etc, such as `public_ip` and `public_subnets` that must be written as defined in the Terraform documentation.
 - Error of `Your query returned no results` when `aws_ami`, or any resource name, is used is often caused by (1) no available resource in the definition within the specified region, (2) name filter match with the current naming convention.
 - Terraform state, tracked by the `terraform.tfstate` file, is the kept and consistently updated records of resources managed by Terraform. When `terraform apply` is executed, terraform compares the record in its state with the actual record, that is available service in the actual environment. 
 - If the `terraform.tfstate` file is accidentally deleted, Terraform can no longer track the resources and the next plan might recreate or duplicate resources
 - Another important and related file is the `terraform.tfstate.backup` which backs up the previous state file before Terraform writes anything new to the state file. It is used for recovery in case of accidental modification. The state file serves as resource and dependency management tool
   It will then plan for creating or modifying the services as defined in the terraform file, if it does not exist in the actual environment.
 - Idempotency - due to the state tracking, it does not matter the number of times the `terraform apply` is run, it will only apply once as the state would indicate that the service is already in place.
 - Drift - when a service is already in the real computing environment, but not tracked by Terraform state, it is recommended such service is imported into the terraform state for immediate and subsequent management to avoid duplication because TF would re-create resources that the state has no knowledge of. 
 - It could also be that a hithertho tracked real life infrastructure has been altered by an external pipeline, person, or agent. State file now no longer matches the real world configuration
 - There are terraform state commands that can be used to manipulate the state without a complete destruction of the existing resource, especially if it is just trivial activiites like file naming, resource migration, etc. These are further described in the `Commands and their uses` section.
 - Almost every thing you build, especially as resource, has its TF-recognizable resource type name which must conform. This also applies to field name within the resource.
 - The Terraform workflow starts with (i) write - creating and modifying the TF configuration files (this is done by you), (ii) plan - preview changes before applying them (TF does this based on what it sees in the configuration files),
   (iii) apply - TF now implements the configuration written and planned. Best practices for `terraform apply` include (a) before apply - always review plan; ensure in you're in the right directory; test in non-production, (b) during apply - read the plan carefully,
   watch for unexpected changes; be patient with large applies, and (c) after apply - verify changes, commit your configurations and document significant changes.
  - Whenever a TF project has different sub-directories of different even if similar Terraform configurations, `terraform init` has to be run seperately for each of these sub-directories so that their respective configurations are initialized.
  - Marking a variable as `sensitive = true` does not prevent it from being written to state. It only ensures that the value is redacted in the CLI output and logs, but still stored in the state file. Therefore, the state file can contain sensitive values in plaintext by default. 
  -  You can use `sensiitve` in input variable to prevent TF from outputing it during plan and apply. The exception to this is if the said sensitive parameter is used as part of another concatenated output variable. That is, if such values are not flagged as `sensitive = true`.
  - Protecting secrets is reliably through remote backend with encryption at rest (security) and locking to prevent concurrent writes to state file. Other benefits include collaboration and audit trails through versioning 


 ### Basics of HashiCorp Configuration Language (HCL)
 - Code is generally organized into blocks and these are like kind of containers that group related configuration together.
    ```terraform
        block_type "block_label" "block_label"{
            first_argument = expression or value
            second_argument = expression or value
        }
    ```
- Comments can be added when as a single line with # comment or /** block comment **/
- Data blocks are used for retrieving information about existing resources
- Terraform does not pass variables between the different files of the same module, like we do `import` in `Python`, for example. It loads them together regardless of their filenames
    - What I have in the `first-steps/instance.tf` can become:
     - `variables.tf`

    ```terraform
        variable "aws_region" {
            description = "AWS region to deploy resources"
            type        = string
            }
    ```
     - `provider.tf`

    ```terraform
       provider "aws" {
        region = var.aws_region
        }
    ```
     - `instance.tf`

    ```terraform
        resource "aws_instance" "example" {
            ami           = data.aws_ami.ubuntu.id
            instance_type = "t2.micro"

            tags = {
                Name = "example"
            }
            }
    ```
     - `terraform.tfvars`

    ```terraform
        aws_region = "us-west-2"
    ```
 - Block definition could have three types (i) block type, (ii) resource type and, (3) reference name. In the example of `instance.tf` above, block type is 
 `resource`, resource type is `aws_instance`, and reference name is `bar`.
 The resource block is core, helps in defining specific infra to be created. In defining the resource block, we will name the type and specify the configurations, then the unique identifier for the resource.

 - For variables, their block type must be named `variable` as 

    ```terraform
        variable "image_id" = {
            type = string
            sensitive = true # To prevent being output into console during TF plan and apply, but still accessible in the state file.
        }
    ```
 - Variables are usually declared in `variables.tf` file, but assigned values in a `.tfvars` file which could be more than one. For example, you can have `prod.tfvars` and `dev.tfvars` which assign different variable values, based on the environment, to the same variable declared in the `variables.tf` file.
 - Variable can also be validated through a conditional statement that checks if the provided value meets the condition. This is known as validation rule.
 - There is also `output` as a block name. They are used in writing out resource attributes. For example, an EC2 instance's public IP address can be read out, even as input for another variable value.
 - Embrace appropriate use of file extensions, formatting, organization, commenting and documentations, and avoid using hard-coded values.
 - TF supports equality `==`, `!=`, `>`, `>`, `<=`, `>=`, `&&`, `||`, and unary `!`
 - The important difference between `for` and `for_each` loop is that, the former is used on list, map, or any data structure with iterable capability, but the latter is for nested block, allowing looping over data and output multiple literal blocks.
 - Considering the difference between `count` and `for_each`: For a conditional statement of whether a resource should be created or not (1 or 0), `count` will be sufficient. However, when it becomes two or more resources, `count` is limited in versatility because it works with List data type and a deletion of one item in the list will make the access index number to shift, breaking the access. 
 - Map data type, where `for_each` shines solves this problem because key/value is used (not the index) as access point and they do not change based on item deletion.
 - Terraform block types are:
  (i) Provider - to connect TF to cloud platforms, 
    - When usingthe same provider of different multiple configurations in the same project, we need to provide the `alias` attribute for each of these configurations. Therefore, the provider alias is now referenced in each of the resource block.

    ```terraform
      provider "aws"{
        alias = "dev"
        region = "us-east-1"
      }
      provider aws{
        alias = "prod"
        region = "us-west-1"
      }

      resource "aws_s3_bucket" "dev_bucket"{
        provider = aws.dev
        bucket = "my-dev-bucket
      }
    ```
    - When alias is not provided in a provider bloc, and resource not referencing an alias is assumed to be for the provider without alias.

  (ii) resource - the infra created, updated and deleted, When resource name is being changed, to avoid complete deletion and new creation, the `moved` bloc can be used to move the old resource address to a new one.
  ```terraform
      moved {
        from = aws_instance.web
        to = aws_instance.web_new
      }
  ```
  (iii) data - to retrieve information about existing resources. This does not create a new resource; best used for existing infra not to be created or managed by TF but needs its data for TF's usage
  The data block helps in querying to retrieve such information, 
    ```terraform 
      data "aws_vpc" "prod"{
        filter {
          name = "tag:name"
          values = ["prd-vpc"]
        }
      }
    ```
    This can then be referenced in what is called attribute referencing -
    ```terraform 
      resource "aws_subnet" "public"{
        vpc_id = data.aws_vpc.prod.id
        cir_block = "10.0.6.0/24"
      }
    ```

 (iv) variable - reusable code with defined values that can be customized. Helps in parameterizing configurations with different variables required in dynamic setups environments.
 There are three types of variables in Terraform, namely, the input variable which is defined by the `variable` keyword; the `output` variable, also with the `output` keyword
 and used to dynamically pass values, especially from importing modules to root (consuming) modules, and local, using the `locals` keyword.
 This, therefore, helps in code reusability.

    ```terraform 
      variable "vm_datacenter_east" {
        description = "name of the datacenter"
        type = string
        default = "prd-workload"
      }
    ```
  All information in a defined variable bloc is optional, including the type of the variable.
  The primitive variable types are string, number, bool. The good thing about specifying the data type is, it enforces the type of the value that can be passed to the variable.
  Complex variable types are List (ordered list that can be accessed through index), Set (unique unordered list that cannot be accessed through index), Map (key-value pair).
  Variable can be accessed through `var.<variable_name>` structure in single value variable. 
  There are different ways of setting values for variables - (a) setting from the default value attribute when the variable is declared, (b) using the environment variable (TF_VAR used in session), 
  (c) `.tfvars` file which serves like a config file, but dedicated to set variable values, and (d) command line using the `-var="key=value` to set up a specific variable value. 
  The CLI variable set overrides the default values and those in `.tfvars` files. 
  The order of precedence - how terraform resolves variable values from different sources: i. command line flags -> ii. *.auto.tfvars files -> iii. *.tfvars -> iv. environment variables -> v. variable block defaults
  
 (v) output - displays or shares essential information about resources after deployment; enables module integration by allowing data passing from one module to the others;
 improves workflow efficiency. Outputs are stored in the Terraform state file and can be accessed without rerunning the configuration, but rather by using the `terraform output` command.

 (vi) terraform - settings like version about TF, the backend setting, S3/dynamo db to be used for remote state file management, etc. In essence, it sets up global configuration of the TF to be used in a project. Worth noting that, the backend configuration goes to the terraform bloc, not the provider's bloc.

 (vii) module - reusable configurations that group related resources together so that they can share configuration. `version` argument can be included in the `module` block that sources from a registry to pin down a specific module release and avoid unneccesary upgrades. TF modules can be passed inputs through the consuming root module. 
 However, for this to be possible, the imported module must have declared the variable with or without a default value.
 A variable value assigned to the imported module can be dynamically accessed by the root module if the variable is declared as outputs in the importing module.

 ```terraform 
    module "from_mymodule"{
      source = "./mymodule"
      myValue = "123" # here my value must have been declared as variable in the source (mymodule) module's variable
    }
    module "other_module"{
      public_ip = module.mymodule.instance_public_ip
    }
    # In ./mymodule/output.tf
    output "instance_public_ip"{
      value = aws_instance.myinstance.public_ip
    }
 ```
 
 (viii) import - pulling in existing resources into TF management

### Resource Referencing
- HCL supports dynamic configurations whereby Terraform uses the properties from one resource as an input in another, avoiding hardcoding.
- Terraform also automatically maps dependencies by determining the order of resource creation based on references. This is called implicit dependency.
- Terraform uses resource identifiers where resource is given a unique name that allows it a unique address in the state file. This address can then be referenced by other resource.

### Resource Graph
- After running `terraform plan`, TF automatically builds a dependency graph from the configuration files to determine the order in which the `create`, `update` or `destroy` will be applied.
- The order of the resource declaration in the `.tf` files does not matter.
- Resource graph helps TF to achieve parrallel execution and also serves as the foundation of understanding resource referencing. That is, which resources points to the other to determine the dependencies and which resource needs to be built/created before the other. 
  This also helps in understanding when to use the explicit `depends_on`.
- Dependencies could be implicit or explicit. The implicit dependencies are automatic references to another resource that Terraform already knows about. The explicit is manual, needed to state when TF cannot automatically identify the dependencies. The argument `depends_on` is used for explicit dependency.
- Terraform walks the resource graph through parrallel execution. This means nodes are processed as soon as their dependencies are satisfied and the non-dependent resources are created/modified simultaneously. The default configuration in Terraform allows it to manage 10 operations in parrallel.
This can be modified through the `-parallelism` flag. 
- `terraform apply -parallelism=5` - used in modifying the default number (i.e. 10) of the parrallel operations that TF can apply. Parallelism flag can be applied to `plan`, `apply` and `destroy`. Use cases for applying the parallelism flag to reduce the number of operations to be parallelized are 
(a) managing providers' API rate limit, or (b) slowing down the operations during debugging and troubleshooting for visual walkthrough.

### Terraform Core Components
- Core - this is the CLI tool that provisions and manages the infrastructure resources defined in the TF configuration files.
- Providers - these are the public cloud providers, SaaS offerings, etc., which serve as bridge in bringing into built what the configuration files define.
  Providers give Terraform the neccesary instructions to communicate with the platforms.
- Resources - these are the infrastructure components that are managed by Terraform. These can vary from virtual machines, to databases, to repository, etc.
  The resources have their standard referenced names and attributes in declaring their configuration set up.
- State - this is what helps Terraform maps the desired configuration with the real world resources on the target platform. Can be described as Terraform memory.

### Commands and their uses
Terraform CLI generally provides unified workflow that ensures consistency and repeatability.

`terraform init` - to initialize the terraform backend server based on the defined utility provider. It's the first command to run in a new Terraform project. It produces `.terraform` directory (advisable to be .gitignored, not a source code and should not be committed) which contains the `providers` and `modules` sub-directories. 

`terraform init -reconfigure` allows you to reconfigure the backend without copying the exisiting state. It supports changing the backend configuration without transfering the existing state data.

`terraform init -migrate-state` is used to migrate state data from one backend to another (typically from local to remote or vice versa), rather than simply reconfiguring the backend without copying the existing state.

The `.terraform/providers` stores cached versions of the configuration's providers - a kinda toolbox needed by TF to get its work done. The `.terraform/modules` contains downloaded versions of modules referenced in the configurarion files. 
The command is also going to be required anytime the backend settings changed (provider version, provider change), the module is updated with a new one, etc. `init` also produces `.terraform.lock.hcl` in the working directory. 
This file is expected to be committed, because it ensures everyone working on the project CI/CD uses the same provider version. 

The `.terraform.lock.hcl` file locks dependency versions for consistency across your working environment. `terraform init -upgrade` can be run to upgrade existing providers and modules' versions.

`terraform plan` - Previews changes to be applied. It generates an execution plan that shows the changes TF will make to the real-world resources to match the desired state configuration. The plan shows the resources to be created, giving the opportunity to revise and avoid unintended changes. 
This is the first time that TF reaches out to the providers' platform through its APIs. Though, it is not required since `terraform apply` can be applied directly but it is advisable so that planned changes are reviewed. To output the TF plan for external saving, use `terraform plan -out`.

`terraform plan -refresh-only` - Will show how the state would be updated to match the current real-world values without making any changes. There is also the `apply` option `terraform apply -refresh-only` which updates the state file and can write changes. 
This is used when there is a state drift and the corrective approach chosen is to make the state file to reflect the changes that were externally done to the real world infrastructure. You will then have to edit the configuration file to match the refreshed state file.

`terraform plan -out` - helps in situations whereby plans need to be approved before being applied. The output is guaranted to be applied. Saving terraform plan is through `terraform plan -out=myplan_file.tfplan`. The `myplan_file` is a placeholder for any filename. 
You don't need the extension to be be `.tfplan` either, though it has become a kind of industry convention. Applying the saved plan is through `terraform apply myplan_file.tfplan` command.

`terraform apply` - Apply (Plans and provisions) the resources based on the declaration. Needs to be confirmed by a `yes` input in the prompt. When no change made to the declared resource after it is already ran, it does nothing.
The `apply` operation involves (i) state locking - the state file is locked to avoid concurrent modifications, (ii) state file is updated for each resource when it is succesfully created/modified/destroyed (not at the end of all the operations),
(iii) Terraform does not roll back succesful implementation - they remain in place, (iv) the dependency order is preserved in the sequence the apply is effected. 
TF apply can be done in varieties of ways: (i) The `terraform apply` way where you type 'yes' to confirm. It is also the safest way, (ii) `terraform apply plan.tfplan` way when ypu saved the execution plan. This does not do additional plan and does not request for approval.
(iii) `terraform apply -auto-approve` to skip the comfirmation prompt entirely. Therefore, this must be used cautiously, and (iv) for auto CI/CD pipelines - `terraform apply -auto-approve input=False` to skips approval and not ask for any input.

`terraform apply -var instance_type=[INSTANCE_NAME]` for example, can be used to add variable value to the environment. Another way of using the `apply` command. An exampleof this is `t4.micro`

`terraform apply -target [target-module]` - used to target a particular module for terraform apply. The `[target-module]` can be `module.vpc`, for example.

`terraform taint [resource-name]` - is used when a partiular resource is needed to be re-created. An example in the `terraform/first-steps` directory is `aws_instance.web`. The `terraform apply` command would then be applied to complete the re-creation.

`terraform output` - used to log into the output variable values to the console.

`terraform fmt -recursive` - to format ALL the `.tf` files in all the directories, while `terraform fmt` just formats the `.tf` files in the working directory.

`terraform validate` - checks syntax and configuration correctness. It helps in ensuring the structure is valid. `validate` is only about syntax and structure and does not guarrantee that the configuration
will be succesfully deployed. The command does not communicate with the providers; it's 100% local. Therefore, it's logical to understand that `validate` does not catch every error such as those that will need 
providers' engagement to be caught. This command can only be run after the initialization through `terraform init`.

`terraform destroy` - to destroy all declared resources. Resources managed by TF in the declared workspace are removed. Different ways to use the `destroy` command.
First, through the general explicit command whereby TF does a destruction plan and prompts for an approval 'yes' before applying them. Second, which is more common in real-world pratice -
remove the individual resources no longer wanted from the configuration `.tf` files, and with `terraform apply`, such resources are deleted from the real world space.

`terraform destroy -target=<resource_name>` can be used to destroy name using its address name. But if such resource is not removed from configuration file, TF will attempt
to create it in its next `terraform apply`. Resources not managed bt TF are not going to be affected by the `destroy` command.

`terraform console` - used to demonstrate TF commands, functions, for example, reading terraform configuration, all through the CLI.

`terraform state` - to manage/ manipulate items in the state file. This set of commands comes handy when inspecting the statefile, especially for debugging purpose.

`terraform state list` lists the resources being managed by the state file at the time. Just a quick inventory. No details; no attributes. Just the addresses of the resources being managed.

`terraform state replace-provider` - replace a provider (like AWS) in the state file
Other `terraform state` (legacy, but stil functional) related commands are:
  - `terraform state mv` - move an item in the state (or rename). The `moved` bloc addresses this in the Terraform's HCL.
  - `terraform state pull` - pull current state and outpfut to stdout
  - `terraform state push` - overwrite state by pushing local file to statefile
  - `terraform state rm` - remove item from state

`terraform show` - to display information about your managed infrastructure. Displays the entire state file without requiring any additional arguments.

The `terraform state show` and `terraform state list` are the primary CLI commands. They are best used together by firstly using `terraform state list` to list the addresses of the resource and identify the specifc address that could be further detailed using `terraform state show <address>`

`terraform import` - to bring existing infrastructure under Terraform's management

`terraform workspace` - new (create a new workspace), list (lists all workspace), show (display the current workspace), select (using with <workspace_name>, change to the selected namespace) and delete (to delete a workspace; though you can't delete the default workspace or the current workspace) terraform workspaces

`ssh -i webkey ubuntu@54.167.108.53` where ubuntu is the EC2 (Elastic Compute Cloud) AMI, and 54.167.108.53 is the public ip

### Using Environment variables with the CLI
- Environment variables provide a way of passing configuration settings and credentials into TF without hardcoding them.
- They secure sensitive data API and allows TF to pick them up automatically, especially when interacting with API keys, authentication tokens, etc.
- Commonly used env variables are `TF_LOG` (setting the level of console logging for debugging and monitoring). When set to `TRACE`, you get the most detailed logging for bug reporting. Then followed by `DEBUG` (not as detailed as `TRACE`). Next is `INFO`, showing general information. Next is `WARN`, and lastly, `ERROR`.
- Logging can be enabled at Core and Provider, separately: `TF_LOG_CORE=TRACE` and/pr `TF_LOG_PROVIDER=TRACE`.
- `TF_LOG_PATH` needs to be set as dependency with a log file where the debug messages would be logged.
- Other env variable naming like `TF_VAR_<svr_name>` as an example of variable name to be passed through the environment, requiring it is prefixed by `TF_VAR_` where `svr_name` is just an example of the variable name identifier; 
`AWS_ACCESS_KEY_ID` as an example of any cloud provider security credentials.

### Using the CLI for help
- Terraform's CLI provides some learning resources. First, the autocomplete helps in completing a command by pressing the tab key after typing `terraform`. However, the autocomplete installation must be first done through `terraform -install-autocomplete`.
- `terraform --help` is also very handy as it lists all TF commands with accompnaying short descriptions. For specific command, `terraform <command> --help` gives a breakdown what the command does. For example, `terraform apply --help` gives  a breakdown of what the `apply` command does.

### Provisioning
Installing software on provisioned EC2 instance, for example: there are tools, capable of SSHing to the instance, like Ansible to handle this.
TF makes a way to also do this through `user_data` functionality. It will help in making software available on your instance while creating it. When making new updates to the instance, the instance is re-created. More importantly, with `user_data`, TF doesn't need SSH access to have it executed.

The `user_data` can be used to pass templates - mimicking Dockerfile-type of installation instruction statements, to install software into the SSH. This then can be observed when SSHed to the EC2, go sudo, and check the `var/log/cloud-init-output.log`.
Additional data can be synced from storage such as AWs S3 bucket into the EC2 instance - achieveable by passing s3 bucker attributes into the `user_data` bloc in the EC2, and ensure that a S3 sync command is added into the template (like `web.tpl`) that would be installed.

The `user_data` is the recommended approach from the TF documentation. However, there is also `provisioner` (of a last resort).

There is AWS Cloud Control API for providers without standards AWS APIs

### Terraform remote state
- Terraform remote state is to allow multiple teams working on the same infrastructure to have access to the state file. This can be AWS S3, Azure Blob storage, etc.
- For remote backends, state locking procedure is important to prevent multiple applications on the same states at the same time. AWS Dynamo db can be used in this situation for managing state lock is the AWS S3 is used to keep the state file remotely.
  - A record is written in the dynamodb table when a `terraform apply` is applied. 
  - When someone also makes the `terraform apply`, TF firstly checks the dynamodb table and only applies when there is no existing lock.
- When the `terraform.tfstate` file is deleted, Terraform does not know the remote state anymore, so it has to be manually re-created.
- Secrets can be stored in a local state file. Only a remote state won't make state file saved in disk, but rather in memory.
- Security can be further enhanced on the remote state file storage - enabling encryption at rest, restricted access to only the TF admins, backend TLS

### Data sources
- These are used in reading resources' output variable values. They allow data to be fetched or computed even from outside Terraform resources.
- While resources are created, datasources are looked up to for information retrieval.
- The three common used data sources are (i) `aws_caller_identity` - to get access to the effective Account ID, User ID and ARN that TF is authorized for, (ii) vpc id, and 
- `locals` is a keyword in passing variables values in TF. 
```terraform
  locals {
    vcp = module.vpc_id.actual_id
  }

```
Then, `vcp_id = local.vcp` will point to the vcp in the locals. For `module.vpc_id.actual_id` to work, there MUST be `module.vpc_id.output` where `actual_id` is one of the variables declared as outputs for the `vpc_id` module.
- Comparing data sources with variables: variables are static and datasources are dynamic.

### HashiCorp Platform (HCP) Terraform
- HCP Terraform is a hosted service that helps teams use Terraform to provision infrastructure. It helps teams collaborate. manage remote state and automate workflows.
- Not a different type of Terraform. Same code still works; the where and how the code runs is what changes
- HCP helps with secure remote storage with a single source of truth, encrypted at rest and state locking built-in. Remote execution and governance and policy (cost estimation and drift detection).
- Configuration written locally, but `plan` and `apply` execute remotely. Results are streamed back to the CLI.
- The purpose of a run trigger in HCP Terraform is to automatically queue a new run in one workspace after another workspace applies succesfully. This helps in orchestrating the workflow and dependencies between different workspaces and ensuring that changes are applied in the correct order.
- The recommended steps (workflow) for deploying a new resource in a HCP terraform connected to a version-controlled system repository is (a) add the new resource block to the TF configuration in the repo, -> (b) open a pull request with the change, -> (c) after the plan is generated, approve the apply in HCP terraform.
- When running terraform plan in a CLI-driven workflow with HCP Terraform, the plan operation is executed on the HCP terraform infrastructure and the results are then streamed back to your terminal for review and analysis. 
- This allows you to see the planned changes and the potential impacts directly from the HCP Terraform environment.
- The HCP Terraform private registry allows you to publish and maintain a set of custom modules that are only accesible within your organization.
- The HCP Terraform agents are responsible for executing Terraform runs in the HCP environment. They do not have the functionality to publish and maintain custom modules for organizations.
- A `cloud` bloc,within the `terraform` bloc, instead of `backend` bloc, is used for remote state configuration when using the HCP terraform. Both `cloud` and `backend` cannot co-exist within the same project configuration. The token login can be passed as an env variable using `TF_TOKEN_app_terraform_io=<token>` especially when using CI/CD pipeline to run the cloud terraform execution.
- There are four types of tokens in HCP Terraform - organizational tokens (for managing teams, memberships, but does not have permission to run plans), team tokens (often used by automated services like CI/CD), user token (for user account permission level), audit token (provides read-only access)

### Terraform Cloud (Workspaces)
- Terraform cloud workspaces are different than the local TF workspaces.
- Local workspaces still use the same directory, with the same variables and credentials. The state is empty for every workspace, but the state is just another
file within the same project.
- Therefore, Terraform workspaces is an inbuilt feature that helps in managing multiple environments from a single Terraform configuration
  Consider managing dev, pre-prod, QA, etc, different environment but of the same configuration. Instead of creating multiple working directories, of the same code and subject to multiple places for continous code maintenance, workspaces solves this problem. 
  A single working directory deploys to multiple places and each of them has its own state file.
  Workspace is a named container for a separate instance of your Terraform state. Additional workspace is created in `terraform.tfstate.d/`, and in this each 
  environment has its own sub-directory. Terraform workspace (sub) commands are used in working with workspace.
- Terraform cloud is more isolated - every project is with its own variable, secrets, credentials and state. State supports multiple versions.
- Workspace is recommended in Terraform cloud to split monolithic teraform projects into smaller projects.
- Terraform Cloud has Sentinel, a paid feature that provides embedded policy-as-code framework.
- Sentinel allows administrators to write policy rules (encryption, S3, tag, etc) to put controls in place to prptect or restrict what can be applied to the infrastructure

### MD to PDF command
```pandoc tf_notes.md --pdf-engine=typst -o tf_notes.pdf```