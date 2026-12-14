// Lookup Integration user via Constants;
User intUser = Constants.Users.IntUser;
if (intUser == null) {
    System.debug('\n\n Integration User was not found. \n');
    return;
}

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
