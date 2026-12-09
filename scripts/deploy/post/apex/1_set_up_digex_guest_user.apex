// Find DigEx Guest User;
final String SITE_NAME = 'DigEx';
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
final User guestUser = sitesList[0].GuestUser;

update new User(Id = guestUser.Id, FirstName = 'Anon', LastName = 'Ymous 🕶️');

PermissionSetService service = PermissionSetService.getInstance();
service.assign(
    guestUser.Id,
    Sets.of(Constants.PermissionSets.Minlopro_DigExGuestUser.Name, Constants.PermissionSets.Minlopro_PSG_DigExUser.Name)
);
