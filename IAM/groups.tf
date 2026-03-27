
resource "aws_iam_group" "group1" {
  name = "Engineers"
  path = "/groups/"
}

resource "aws_iam_group" "group2" {
  name = "Managers"
  path = "/groups/"
}

resource "aws_iam_group" "group3" {
  name = "Education"
  path = "/groups/"
}

resource "aws_iam_user_group_membership" "education_membership" {
    for_each = {
      for name, user in aws_iam_user.users : name => user
      if user.tags["Department"] == "Education"
    }
    user     = each.value.name
    groups   = [aws_iam_group.group3.name]
}
resource "aws_iam_user_group_membership" "manager_membership" {
    for_each = {
      for name, user in aws_iam_user.users : name => user
      if contains(keys(user.tags), "JobTitle") && can (regex("Manager|CEO", user.tags["JobTitle"]))
    }
    user     = each.value.name
    groups   = [aws_iam_group.group2.name]
}
resource "aws_iam_user_group_membership" "engineer_membership" {
    for_each = {
      for name, user in aws_iam_user.users : name => user
      if user.tags["Department"] == "Engineering"
    }
    user     = each.value.name
    groups   = [aws_iam_group.group1.name]
}
