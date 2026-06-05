variable "certificates" {
  type = map(object({
    certificate_ref = string
    private_key_ref = optional(string)
    passphrase_ref  = optional(string)
    name            = optional(string)
    common_name     = optional(string)
    trusted         = optional(bool, true)
  }))
  description = "Mapa certyfikatów do importu. Referencje Vault mają format <kv-v2-mount>/<secret-path>:<key>, np. infrastructure/vault-rachuna-dev/iac-vault/router.rachuna.dev:certificate."

  validation {
    condition = alltrue([
      for _, certificate in var.certificates :
      length(split(":", certificate.certificate_ref)) == 2 &&
      length(split("/", split(":", certificate.certificate_ref)[0])) >= 2 &&
      (
        certificate.private_key_ref == null ||
        (
          length(split(":", certificate.private_key_ref)) == 2 &&
          length(split("/", split(":", certificate.private_key_ref)[0])) >= 2
        )
      ) &&
      (
        certificate.passphrase_ref == null ||
        (
          length(split(":", certificate.passphrase_ref)) == 2 &&
          length(split("/", split(":", certificate.passphrase_ref)[0])) >= 2
        )
      )
    ])
    error_message = "certificate_ref oraz opcjonalne private_key_ref i passphrase_ref muszą mieć format <kv-v2-mount>/<secret-path>:<key>."
  }
}
