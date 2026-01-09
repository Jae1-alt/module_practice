
# Modular Infrastructure Architecture with Terraform

> **"Infrastructure as Lego Blocks"**
> *A demonstration of modern Infrastructure-as-Code (IaC) principles using decoupled, reusable Terraform modules.*

---

## 📖 The Concept: Why Modules?

In this project, we move away from the "Monolithic" approach (one giant `main.tf`) to a **Modular** approach. By treating infrastructure components as distinct, reusable "black boxes," we achieve:

1.  **Encapsulation:** The *how* is hidden inside the module; the root user only cares about *what* they need.
2.  **Reusability:** The `ec2_plus` module can be used 50 times for 50 different apps without rewriting code.
3.  **Interoperability:** Modules "talk" to each other using Outputs and Inputs.

---

## 🏗 The Architecture

This project consists of two core distinct modules that work in a **Producer-Consumer** relationship:

### 1. The VPC Network Module (The Foundation)
* **Role:** Sets up the plumbing. It "Produces" the infrastructure identifiers.
* **Responsibilities:** Creates VPCs, Subnets, Internet Gateways, and Route Tables.
* **Key Output:** Exposes the `vpc_id` and `subnet_id` so other resources know where to live.

### 2. The EC2 Plus Module (The Application)
* **Role:** Deploys the compute power. It "Consumes" the infrastructure identifiers.
* **Responsibilities:** Launches Instances, configures Security Groups, and handles Bootstrapping (User Data).
* **Key Input:** Requires a `vpc_id` and `subnet_id` to function.

---

## 🔌 The Integration: How They Connect

The magic happens in the **Root Module** (`./main.tf`). This is where we wire the two distinct modules together.

Notice how the **Outputs** from the Network module become the **Inputs** for the Compute module.

```hcl
# STEP 1: Deploy the Network (The Producer)
module "network" {
  source = "./modules/vpc_networking"

  environment = "prod"
  vpc_cidr    = "10.0.0.0/16"
}

# STEP 2: Deploy the Compute (The Consumer)
module "app_server" {
  source = "./modules/ec2_plus"

  # 1. Dependency injection happens here!
  # We pull the ID *out* of the network module and pass it *into* the EC2 module.
  vpc_id    = module.network.vpc_id
  subnet_id = module.network.public_subnet_id

  # 2. Standard Configuration
  instance_count    = 2
  instance_name     = "web-app"
  user_script       = "scripts/install_apache.sh"
  
  # 3. Security Rules
  ingress_rules = {
    "http" = {
      from_port = 80, to_port = 80, 
      ip_protocol = "tcp", cidr_ipv4 = "0.0.0.0/0"
    }
  }
}
```

---

## 📂 Module Details

### Module A: `ec2_plus`

A highly flexible compute module designed to handle both Linux and Windows workloads.

- **Key Feature:** Dynamic `user_data` injection allows scripts to be stored in the project root, keeping logic separate from configuration.
    
- **Key Feature:** Auto-detects OS type to handle password decryption for Windows vs. SSH keys for Linux.
    

### Module B: `vpc_networking` 

The networking foundation that provides a secure isolation layer.

- **Key Feature:** automatic creation of public/private subnets.
    
- **Key Feature:** Exports critical IDs (`vpc_id`, `subnet_id`) as outputs for other modules to consume.
    

---

## 🚀 Deployment Workflow

Because we are using modules, the deployment workflow remains simple regardless of complexity:

1. **Init:** `terraform init` (Downloads the module code).
    
2. **Plan:** `terraform plan` (Calculates the dependency graph—Terraform knows it must create the Network _before_ the EC2).
    
3. **Apply:** `terraform apply` (Builds the infrastructure).
    

---

## 🧠 Key Learnings & Patterns Used

- **DRY (Don't Repeat Yourself):** We wrote the code for an EC2 instance _once_ (in the module) and can now instantiate it _infinite_ times.
    
- **Loose Coupling:** The EC2 module doesn't know _how_ the VPC was built; it just asks for an ID. This allows us to swap out the network module later without breaking the server code.
    
- **Data Flow:** Demonstrated the flow of State:
    
    - _Resource Attribute_ $\rightarrow$ _Module Output_ $\rightarrow$ _Root Variable_ $\rightarrow$ _Module Input_.