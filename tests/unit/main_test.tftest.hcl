# Unit Tests: tf-atom-iam-openid-connect-provider-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run specific:     terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# NOTE: assertions target plan-KNOWN values only (the `enabled` flag,
# resource count, and input pass-throughs). Computed attributes such as
# the provider ARN are unknown under a mock provider and are not asserted on.

mock_provider "aws" {}

variables {
  # tf-label identity
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required inputs
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

# ---------------------------------------------------------------------------
# When enabled (default), the OIDC provider resource is planned.
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "enabled output should be true when the module is enabled"
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.this) == 1
    error_message = "exactly one OIDC provider should be planned when enabled"
  }

  assert {
    condition     = aws_iam_openid_connect_provider.this[0].url == "https://token.actions.githubusercontent.com"
    error_message = "url input should pass through to the OIDC provider resource"
  }

  assert {
    condition     = contains(aws_iam_openid_connect_provider.this[0].client_id_list, "sts.amazonaws.com")
    error_message = "client_id_list input should pass through to the OIDC provider resource"
  }
}

# ---------------------------------------------------------------------------
# When disabled, no resources are created and outputs are null.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "enabled output should be false when the module is disabled"
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.this) == 0
    error_message = "no OIDC provider should be planned when disabled"
  }

  assert {
    condition     = output.oidc_provider_arn == null
    error_message = "oidc_provider_arn should be null when the module is disabled"
  }
}
