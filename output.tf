output "certificate_ids" {
  value = merge(
    { for name, certificate in routeros_system_certificate.this : name => certificate.id },
    { for name, script in routeros_system_script.import_ca_certificate : name => script.id },
  )
  description = "ID certyfikatów z kluczem oraz skryptów importujących certyfikaty CA do RouterOS."
}

output "certificate_names" {
  value = merge(
    { for name, certificate in routeros_system_certificate.this : name => certificate.name },
    { for name, certificate in local.certificates_without_private_key : name => coalesce(certificate.name, name) },
  )
  description = "Nazwy certyfikatów importowanych do RouterOS."
}
