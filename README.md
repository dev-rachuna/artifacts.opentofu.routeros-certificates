# <img src=".gitlab/opentofu.png" alt="opentofu" height="30"/>  routeros-certificates

::include{file=.gitlab/badges.md}

Moduł opentofu do zarządzania certyfikatami routerów ROS.

## Użycie

```hcl
module "routeros_certificates" {
  source = "git::https://gitlab.com/dev.rachuna/artifacts/opentofu/routeros-certificates.git"

  certificates = {
    "router.rachuna.dev" = {
      certificate_ref = "infrastructure/vault-rachuna-dev/iac-vault/router.rachuna.dev:certificate"
      private_key_ref = "infrastructure/vault-rachuna-dev/iac-vault/router.rachuna.dev:private_key"
      passphrase_ref  = "infrastructure/vault-rachuna-dev/iac-vault/router.rachuna.dev:passphrase"
      trusted         = true
    }
  }
}
```

Referencja Vault ma format `<kv-v2-mount>/<secret-path>:<key>`. Dla przykładu
`infrastructure/vault-rachuna-dev/iac-vault/router.rachuna.dev:certificate`:

- `infrastructure` to mount KV v2,
- `vault-rachuna-dev/iac-vault/router.rachuna.dev` to ścieżka sekretu,
- `certificate` to klucz w danych sekretu.

Provider `vault` i `routeros` należy skonfigurować w module wywołującym.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10.5 |
| <a name="requirement_routeros"></a> [routeros](#requirement\_routeros) | 1.99.1 |
| <a name="requirement_vault"></a> [vault](#requirement\_vault) | 5.9.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_routeros"></a> [routeros](#provider\_routeros) | 1.99.1 |
| <a name="provider_vault"></a> [vault](#provider\_vault) | 5.9.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [routeros_file.ca_certificate](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/file) | resource |
| [routeros_system_certificate.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/system_certificate) | resource |
| [routeros_system_script.import_ca_certificate](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/system_script) | resource |
| [routeros_x509.ca_certificate](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/data-sources/x509) | data source |
| [vault_kv_secret_v2.certificate](https://registry.terraform.io/providers/hashicorp/vault/5.9.0/docs/data-sources/kv_secret_v2) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_certificates"></a> [certificates](#input\_certificates) | Mapa certyfikatów do importu. Referencje Vault mają format <kv-v2-mount>/<secret-path>:<key>, np. infrastructure/vault-rachuna-dev/iac-vault/router.rachuna.dev:certificate. | <pre>map(object({<br/>    certificate_ref = string<br/>    private_key_ref = optional(string)<br/>    passphrase_ref  = optional(string)<br/>    name            = optional(string)<br/>    common_name     = optional(string)<br/>    trusted         = optional(bool, true)<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_certificate_ids"></a> [certificate\_ids](#output\_certificate\_ids) | ID certyfikatów z kluczem oraz skryptów importujących certyfikaty CA do RouterOS. |
| <a name="output_certificate_names"></a> [certificate\_names](#output\_certificate\_names) | Nazwy certyfikatów importowanych do RouterOS. |
<!-- END_TF_DOCS -->

---

::include{file=.gitlab/footer.md}
