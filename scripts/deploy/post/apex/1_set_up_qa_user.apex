// Lookup QA user by alias;
final String qaUserAlias = 'qauser';
List<User> foundUsers = [SELECT Id FROM User WHERE Alias = :qaUserAlias AND IsActive = TRUE LIMIT 1];
if (foundUsers.isEmpty()) {
    System.debug(String.format('\n\n QA User with [{0}] alias was not found. \n', Lists.of(qaUserAlias)));
    return;
}

// Set up QA user;
User qaUser = foundUsers[0];

// Switch to custom profile + update QA user details;
update new User(
    Id = qaUser.Id,
    FirstName = 'Bugsy',
    LastName = 'Hunter 🐞',
    UserRoleId = Constants.Roles.DX_User.Id,
    ProfileId = Constants.Profiles.MinloproUser.Id,
    UserPermissionsKnowledgeUser = true,
    UserPreferencesUserDebugModePref = true,
    UserPermissionsSupportUser = true // Enables 'Service Cloud User' flag
);

// Add user to public groups;
List<Id> groupIds = new List<Id>{ Constants.Groups.OrgUsers.Id, Constants.Groups.LogsViewers.Id };
List<GroupMember> gMembers = new List<GroupMember>();
for (Id groupId : groupIds) {
    gMembers.add(new GroupMember(GroupId = groupId, UserOrGroupId = qaUser.Id));
}
Database.insert(gMembers, false);

// Assign PSG intended for internal users;
PermissionSetService service = PermissionSetService.getInstance();
service.assign(
    qaUser.Id,
    Sets.of(Constants.PermissionSets.Minlopro_PSG_InternalUser.Name, Constants.PermissionSets.Minlopro_PSG_DigExUser.Name)
);
