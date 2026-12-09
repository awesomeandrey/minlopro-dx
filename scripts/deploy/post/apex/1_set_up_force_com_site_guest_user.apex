// Find Force.com Site Guest User;
final String SITE_NAME = 'MinloproForceComSite';
List<Site> sitesList = [
    SELECT Id, Name, GuestUserId, GuestUser.Name, GuestUser.UserType
    FROM Site
    WHERE Name = :SITE_NAME
    LIMIT 1
];
if (sitesList.isEmpty()) {
    System.debug(String.format('\n\n Site was not found: [{0}] \n', Lists.of(SITE_NAME)));
    return;
}
final User forceComSiteGuestUser = sitesList[0].GuestUser;

update new User(Id = forceComSiteGuestUser.Id, FirstName = 'Peek', LastName = 'Aboo 👀');

PermissionSetService service = PermissionSetService.getInstance();
service.assign(forceComSiteGuestUser.Id, Sets.of(Constants.PermissionSets.Minlopro_ForceComSite.Name));
