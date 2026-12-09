public without sharing class ScriptWorker {
    void setup() {
        final Id adminUserId = UserInfo.getUserId();

        // Assign PSGs
        Set<String> psOrPsgNames = new Set<String>{
            Constants.PermissionSets.Minlopro_PSG_Admin.Name,
            Constants.PermissionSets.Minlopro_PSG_DigExUser.Name
        };
        PermissionSetService service = PermissionSetService.getInstance();
        service.assign(adminUserId, psOrPsgNames);

        // Customize Admin user settings
        update new User(
            Id = adminUserId,
            UserRoleId = Constants.Roles.DX_Admin.Id,
            FirstName = 'Root',
            LastName = 'Admiral 👨🏻‍💻',
            Title = 'Administrator',
            UserPreferencesUserDebugModePref = true,
            Country = 'United States',
            FederationIdentifier = UserInfo.getUserName(),
            ExternalId__c = UserInfo.getUserName(),
            UserPreferencesHasSentWarningEmail = true,
            UserPermissionsKnowledgeUser = true,
            UserPermissionsSupportUser = true // Enables 'Service Cloud User' flag
        );
        User adminUser = [
            SELECT
                Name,
                UserPreferencesUserDebugModePref,
                Country,
                UserRole.Name,
                UserType,
                UserPermissionsKnowledgeUser,
                FederationIdentifier,
                ExternalId__c,
                TimeZoneSidKey
            FROM User
            WHERE Id = :adminUserId
            LIMIT 1
        ][0];

        // Add user to public groups
        List<Id> groupIds = new List<Id>{
            Constants.Groups.OrgAdmins.Id,
            Constants.Groups.OrgUsers.Id,
            Constants.Groups.LogsViewers.Id,
            Constants.Groups.HumanResources.Id
        };
        List<GroupMember> gMembers = new List<GroupMember>();
        for (Id groupId : groupIds) {
            gMembers.add(new GroupMember(GroupId = groupId, UserOrGroupId = adminUserId));
        }
        Database.insert(gMembers, false);

        // Check user details
        DebugTableFormatter formatter = new DebugTableFormatter(
            new List<String>{
                'Id',
                'Name',
                'UserRole.Name',
                'Country',
                'FederationIdentifier',
                'ExternalId__c',
                'TimeZoneSidKey'
            },
            Lists.of(adminUser)
        );
        formatter.log(String.format('⚪ Successfully set up [{0}] user:\n', Lists.of(adminUser.Name)));
    }
}
new ScriptWorker().setup();
