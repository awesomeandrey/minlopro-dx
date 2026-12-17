// Lookup QA user via Constants;
User qaUser = Constants.Users.QaUser;
if (qaUser == null) {
    System.debug('\n\n QA User was not found. \n');
    return;
}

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
