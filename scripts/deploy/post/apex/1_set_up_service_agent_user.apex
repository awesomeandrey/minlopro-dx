// Lookup Service Agent user via Constants;
User serviceAgentUser = Constants.Users.ServiceAgentUser;
if (serviceAgentUser == null) {
    System.debug('\n\n Service Agent User was not found. \n');
    return;
}

// Switch to custom profile + update Service Agent user details;
update new User(
    Id = serviceAgentUser.Id,
    FirstName = 'Byte',
    LastName = 'Botson Service Agent 🤖',
    UserRoleId = Constants.Roles.DX_Admin.Id,
    ProfileId = Constants.Profiles.EinsteinAgentUser.Id
);

// Add user to public groups;
List<Id> groupIds = new List<Id>{ Constants.Groups.OrgUsers.Id };
List<GroupMember> gMembers = new List<GroupMember>();
for (Id groupId : groupIds) {
    gMembers.add(new GroupMember(GroupId = groupId, UserOrGroupId = serviceAgentUser.Id));
}
Database.insert(gMembers, false);

// Assign PSs intended for the Agentforce Service Agent user;
PermissionSetService service = PermissionSetService.getInstance();
service.assign(
    serviceAgentUser.Id,
    Sets.of(
        Constants.PermissionSets.Minlopro_EinsteinAgentLwcExplorerAccess.Name,
        Constants.PermissionSets.Minlopro_LwcExplorerAccessExtended.Name
    )
);
