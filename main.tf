locals {
  certificate_refs = {
    for name, certificate in var.certificates : name => {
      path = split(":", certificate.certificate_ref)[0]
      key  = split(":", certificate.certificate_ref)[1]
    }
  }

  private_key_refs = {
    for name, certificate in var.certificates : name => certificate.private_key_ref == null ? null : {
      path = split(":", certificate.private_key_ref)[0]
      key  = split(":", certificate.private_key_ref)[1]
    }
  }

  passphrase_refs = {
    for name, certificate in var.certificates : name => certificate.passphrase_ref == null ? null : {
      path = split(":", certificate.passphrase_ref)[0]
      key  = split(":", certificate.passphrase_ref)[1]
    }
  }

  vault_secret_paths = toset(distinct(concat(
    [for ref in local.certificate_refs : ref.path],
    [for ref in local.private_key_refs : ref.path if ref != null],
    [for ref in local.passphrase_refs : ref.path if ref != null],
  )))

  vault_secrets = {
    for path in local.vault_secret_paths : path => {
      mount = split("/", path)[0]
      name  = join("/", slice(split("/", path), 1, length(split("/", path))))
    }
  }

  certificates_with_private_key = {
    for name, certificate in var.certificates : name => certificate
    if certificate.private_key_ref != null
  }

  certificates_without_private_key = {
    for name, certificate in var.certificates : name => certificate
    if certificate.private_key_ref == null
  }

  ca_file_names = {
    for name, certificate in local.certificates_without_private_key : name => "terraform-${coalesce(certificate.name, name)}.crt"
  }
}

data "vault_kv_secret_v2" "certificate" {
  for_each = local.vault_secrets

  mount = each.value.mount
  name  = each.value.name
}

data "routeros_x509" "ca_certificate" {
  for_each = local.certificates_without_private_key

  data = data.vault_kv_secret_v2.certificate[local.certificate_refs[each.key].path].data[local.certificate_refs[each.key].key]
}

resource "routeros_system_certificate" "this" {
  for_each = local.certificates_with_private_key

  name        = coalesce(each.value.name, each.key)
  common_name = coalesce(each.value.common_name, each.key)
  trusted     = each.value.trusted

  import {
    cert_file_content = data.vault_kv_secret_v2.certificate[local.certificate_refs[each.key].path].data[local.certificate_refs[each.key].key]
    key_file_content  = data.vault_kv_secret_v2.certificate[local.private_key_refs[each.key].path].data[local.private_key_refs[each.key].key]
    passphrase        = local.passphrase_refs[each.key] == null ? null : data.vault_kv_secret_v2.certificate[local.passphrase_refs[each.key].path].data[local.passphrase_refs[each.key].key]
  }
}

resource "routeros_file" "ca_certificate" {
  for_each = local.certificates_without_private_key

  name     = local.ca_file_names[each.key]
  contents = data.vault_kv_secret_v2.certificate[local.certificate_refs[each.key].path].data[local.certificate_refs[each.key].key]
}

resource "routeros_system_script" "import_ca_certificate" {
  for_each = local.certificates_without_private_key

  name                     = "terraform-import-certificate-${coalesce(each.value.name, each.key)}"
  dont_require_permissions = true
  launch_trigger = sha256(jsonencode({
    certificate = data.vault_kv_secret_v2.certificate[local.certificate_refs[each.key].path].data[local.certificate_refs[each.key].key]
    name        = coalesce(each.value.name, each.key)
    trusted     = each.value.trusted
    version     = 2
  }))
  policy = ["ftp", "read", "write", "policy", "sensitive"]
  source = <<-ROS
    :local certName "${coalesce(each.value.name, each.key)}"
    :local certCommonName "${data.routeros_x509.ca_certificate[each.key].common_name}"
    :local fileName "${routeros_file.ca_certificate[each.key].name}"

    :foreach certId in=[/certificate find where name=$certName] do={
      /certificate remove $certId
    }
    :foreach certId in=[/certificate find where common-name=$certCommonName] do={
      /certificate remove $certId
    }

    /certificate import file-name=$fileName

    :local importedIds [/certificate find where common-name=$certCommonName]
    :if ([:len $importedIds] = 0) do={
      :error "Certificate import failed for $certName"
    }

    :foreach certId in=$importedIds do={
      /certificate set $certId name=$certName trusted=${each.value.trusted ? "yes" : "no"}
    }
  ROS

  depends_on = [routeros_file.ca_certificate]
}
