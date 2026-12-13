environment     = "prd"
location        = "uksouth"
subscription_id = "903b6685-c12a-4703-ac54-7ec1ff15ca43"

platform_workloads_state = {
  resource_group_name  = "rg-tf-platform-workloads-prd-uksouth-01"
  storage_account_name = "sadz9ita659lj9xb3"
  container_name       = "tfstate"
  key                  = "terraform.tfstate"
  subscription_id      = "7760848c-794d-4a19-8cb2-52f71a21ac2b"
  tenant_id            = "e56a6947-bb9a-4a6e-846a-1f118d1c3a14"
}

acr_consumers = [
  {
    workload      = "portal-server-agent-prd"
    identity_name = "id-portal-server-agent-prd"
    role          = "AcrPull"
  },
  {
    workload      = "portal-server-agent-dev"
    identity_name = "id-portal-server-agent-dev"
    role          = "AcrPull"
  },
  {
    workload      = "portal-server-agent-dev-deployment"
    identity_name = "spn-portal-server-agent-development"
    role          = "AcrPush"
  },
  {
    workload      = "xi-powerball-publisher"
    identity_name = "spn-xi-powerball-production"
    role          = "AcrPush"
  },
  {
    workload      = "xi-freezetag-stats-publisher"
    identity_name = "spn-xi-freezetag-stats-production"
    role          = "AcrPush"
  },
  {
    workload      = "xi-casino-publisher"
    identity_name = "spn-xi-casino-production"
    role          = "AcrPush"
  },
  {
    workload      = "xi-dailygames-publisher"
    identity_name = "spn-xi-dailygames-production"
    role          = "AcrPush"
  },
  {
    workload      = "xi-arcade-publisher"
    identity_name = "spn-xi-arcade-production"
    role          = "AcrPush"
  },
  {
    workload      = "xi-bank-publisher"
    identity_name = "spn-xi-bank-production"
    role          = "AcrPush"
  },
  {
    workload      = "xi-redirect-manager-publisher"
    identity_name = "spn-xi-redirect-manager-production"
    role          = "AcrPush"
  },
  {
    workload      = "baremetal-workload-template-publisher"
    identity_name = "spn-baremetal-workload-template-production"
    role          = "AcrPush"
  },
  {
    workload      = "platform-status-web-publisher"
    identity_name = "spn-platform-status-web-production"
    role          = "AcrPush"
  },
  {
    workload      = "trip-side-kick-publisher"
    identity_name = "spn-trip-side-kick-production"
    role          = "AcrPush"
  },
  {
    workload      = "talkwithtiles-publisher"
    identity_name = "spn-talkwithtiles-production"
    role          = "AcrPush"
  },
  {
    workload      = "invite-publisher"
    identity_name = "spn-invite-production"
    role          = "AcrPush"
  },
  {
    workload      = "ns346663-workload-puller"
    identity_name = "ns346663"
    role          = "AcrPull"
  },
  {
    workload      = "ns5019527-workload-puller"
    identity_name = "ns5019527"
    role          = "AcrPull"
  }
]

tags = {
  Environment = "prd"
  Workload    = "platform-registry"
  DeployedBy  = "GitHub-Terraform"
  Git         = "https://github.com/frasermolyneux/platform-registry"
}
