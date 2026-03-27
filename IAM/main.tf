resource "aws_iam_user" "users" {
    for_each = { for user in local.users : user.first_name => user }
    
    name = lower("${substr(each.value.first_name, 0, 1)}${each.value.last_name}")
    path = "/users/"

    tags = {
      "Department" = each.value.department
      "JobTitle" = each.value.job_title

    }
}

resource "aws_iam_user_login_profile" "users" {
  for_each = aws_iam_user.users
  user     = each.value.name
  pgp_key = file("public_key.base64")
  password_reset_required = true

}

resource "aws_iam_user_policy_attachment" "change_password" {
  for_each = aws_iam_user.users
  user     = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

output "passwords" {
  value = {
    for name, profile in aws_iam_user_login_profile.users : name => profile.encrypted_password
  }
}


resource "aws_s3_bucket" "example" {
  bucket = "my-terraform-state-bucket-themoosalah"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}