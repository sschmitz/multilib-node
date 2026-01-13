variable "image_name" {}
variable "default_distro_digest" {}
variable "node_version" {
  default = "24.12.0"
}

variable "matrix" {
  default = {
    item = [
      {
        distro = "bookworm"
        suffix = ""
        base_image = "node:24.12.0-bookworm@sha256:929c026d5a4e4a59685b3c1dbc1a8c3eb090aa95373d3a4fd668daa2493c8331"
        suffixless_base_image = "node:24.12.0-bookworm@sha256:929c026d5a4e4a59685b3c1dbc1a8c3eb090aa95373d3a4fd668daa2493c8331"
      },
      {
        distro = "bookworm"
        suffix = "-slim"
        base_image = "node:24.12.0-bookworm-slim@sha256:732887b2c52d7251840a19d203afc68a61532b1ff8b5bf3b76efd49ded39e908"
        suffixless_base_image = "node:24.12.0-bookworm@sha256:929c026d5a4e4a59685b3c1dbc1a8c3eb090aa95373d3a4fd668daa2493c8331"
      },
      {
        distro = "bullseye"
        suffix = ""
        base_image = "node:24.12.0-bullseye@sha256:8302278f5ee66f9239f185e8f83236db63172a3432d60840c486fdc557d7e6e2"
        suffixless_base_image = "node:24.12.0-bullseye@sha256:8302278f5ee66f9239f185e8f83236db63172a3432d60840c486fdc557d7e6e2"
      },
      {
        distro = "bullseye"
        suffix = "-slim"
        base_image = "node:24.12.0-bullseye-slim@sha256:8302278f5ee66f9239f185e8f83236db63172a3432d60840c486fdc557d7e6e2"
        suffixless_base_image = "node:24.12.0-bullseye@sha256:553730a6761d1aea8d3dc858cc9c62e51880a96f6c2a9bbce0577f53d87bb923"
      },
      {
        distro = "trixie"
        suffix = ""
        base_image = "node:24.12.0-trixie@sha256:971f2778c6d27e3259cb463545e8000843a51d166d0191980c746c637b594321"
        suffixless_base_image = "node:24.12.0-trixie@sha256:971f2778c6d27e3259cb463545e8000843a51d166d0191980c746c637b594321"
      },
      {
        distro = "trixie"
        suffix = "-slim"
        base_image = "node:24.12.0-trixie-slim@sha256:aedca6e0c51cce528fa7914958a19a66fc2f75a3dde295d637202eb6908d3f70"
        suffixless_base_image = "node:24.12.0-trixie@sha256:971f2778c6d27e3259cb463545e8000843a51d166d0191980c746c637b594321"
      },
    ]
  }

  # Validate the internal consistency of the build matrix if a tag (or node_version) is passed
  validation {
    condition = node_version == "" || !contains([for item in matrix.item :
      substr(item.base_image, 0, strlen("node:${node_version}-${item.distro}${item.suffix}@sha256:")) == "node:${node_version}-${item.distro}${item.suffix}@sha256:"
      && substr(item.suffixless_base_image, 0, strlen("node:${node_version}-${item.distro}@sha256:")) == "node:${node_version}-${item.distro}@sha256:"
    ], false)
    error_message = "the build matrix is inconsistent or references node versions other than ${node_version}"
  }
}

# Validate tag passed from CI/CD pipeline
variable "tag" {
  validation {
    condition = tag == "" || tag == "v${node_version}"
    error_message = "expected tag v${node_version}, got ${tag}"
  }
}

# Split node_version into semver components (arcane, but fault-tolerant)
variable "major" {
  default = split(".", node_version)[0]
}

variable "minor" {
  default = split(".", trimprefix(trimprefix(node_version, major), "."))[0]
  validation {
    condition = minor != ""
    error_message = "invalid node_version"
  }
}

variable "patch" {
  default = trimprefix(trimprefix(trimprefix(trimprefix(node_version, major), "."), minor), ".")
  validation {
    condition = patch != ""
    error_message = "invalid node_version"
  }
  validation {
    condition = node_version == "${major}.${minor}.${patch}" || patch == ""
    error_message = "do not overwrite major, minor, patch"
  }
}

# Build target
target "default" {
  name = "${item.distro}${item.suffix}"
  context = "."
  dockerfile = "Dockerfile"
  matrix = matrix
  args = {
    base_image = item.base_image
  }
  tags = concat(
    [
      "${image_name}:${node_version}-${item.distro}${item.suffix}",
      "${image_name}:${major}.${minor}-${item.distro}${item.suffix}",
      "${image_name}:${major}-${item.distro}${item.suffix}",
      "${image_name}:lts-${item.distro}${item.suffix}",
    ],
    # Default distro tags
    item.suffixless_base_image == "node:${node_version}-${item.distro}@${default_distro_digest}"
      ? concat(
          [
            "${image_name}:${node_version}${item.suffix}",
            "${image_name}:${major}.${minor}${item.suffix}",
            "${image_name}:${major}${item.suffix}",
            "${image_name}:lts${item.suffix}",
          ],
          # latest tag
          item.suffix == "" ? ["${image_name}:latest"] : []
        )
      : []
  )
}
