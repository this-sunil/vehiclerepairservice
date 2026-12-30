enum AssistantRole { user, assistant }

extension AssistantRoleX on AssistantRole {
  bool get isUser => this == AssistantRole.user;
}
