// Lookup Integration user by alias;
final String intUserAlias = 'intuser';
List<User> foundUsers = [SELECT Id FROM User WHERE Alias = :intUserAlias AND IsActive = TRUE LIMIT 1];
if (foundUsers.isEmpty()) {
    System.debug(String.format('\n\n Integration User with [{0}] alias was not found. \n', Lists.of(intUserAlias)));
    return;
}

// Set up Integration user;
User intUser = foundUsers[0];

// Switch to custom profile + update Integration user details;
update new User(
    Id = intUser.Id,
    FirstName = 'Bit',
    LastName = 'Shifter 🔌',
    UserRoleId = Constants.Roles.DX_Admin.Id,
    ProfileId = Constants.Profiles.MinloproIntegrationApiOnly.Id
);

// Add user to public groups;
List<Id> groupIds = new List<Id>{ Constants.Groups.OrgUsers.Id };
List<GroupMember> gMembers = new List<GroupMember>();
for (Id groupId : groupIds) {
    gMembers.add(new GroupMember(GroupId = groupId, UserOrGroupId = intUser.Id));
}
Database.insert(gMembers, false);

// Assign PSs intended for integration users;
PermissionSetService service = PermissionSetService.getInstance();
service.assign(
    intUser.Id,
    Sets.of(Constants.PermissionSets.MinloproIntegrationUser.Name, Constants.PermissionSets.MinloproIntegrationUserExtended.Name)
);
