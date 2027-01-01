@SuppressWarnings('PMD')
public without sharing class Constants {
    public static Constants.Org Org {
        get {
            return Org == null ? (Org = new Constants.Org()) : Org;
        }
        private set;
    }

    public static Constants.NamedCredential NamedCredential {
        get {
            return NamedCredential == null ? (NamedCredential = new Constants.NamedCredential()) : NamedCredential;
        }
        private set;
    }

    public static Constants.Files Files {
        get {
            return Files == null ? (Files = new Constants.Files()) : Files;
        }
        private set;
    }

    public static Constants.Users Users {
        get {
            return Users == null ? (Users = new Constants.Users()) : Users;
        }
        private set;
    }

    public static Constants.CustomNotificationsTypes CustomNotificationsTypes {
        get {
            return CustomNotificationsTypes == null
                ? (CustomNotificationsTypes = new Constants.CustomNotificationsTypes())
                : CustomNotificationsTypes;
        }
        private set;
    }

    public static Constants.BusinessHours BusinessHours {
        get {
            return BusinessHours == null ? (BusinessHours = new Constants.BusinessHours()) : BusinessHours;
        }
        private set;
    }

    public static Constants.Profiles Profiles {
        get {
            return Profiles == null ? (Profiles = new Constants.Profiles()) : Profiles;
        }
        private set;
    }

    public static Constants.Roles Roles {
        get {
            return Roles == null ? (Roles = new Constants.Roles()) : Roles;
        }
        private set;
    }

    public static Constants.Groups Groups {
        get {
            return Groups == null ? (Groups = new Constants.Groups()) : Groups;
        }
        private set;
    }

    public static Constants.PermissionSets PermissionSets {
        get {
            return PermissionSets == null ? (PermissionSets = new Constants.PermissionSets()) : PermissionSets;
        }
        private set;
    }

    // Class definitions;

    public class Org {
        public final String ApiVersion = 'v67.0';
        public final String ApiVersionLatest = 'latest';
    }

    public class NamedCredential {
        public final String Loopback = 'SalesforceRestApi1';
    }

    public class Files {
        public final String StandardAssetsLibraryApiName = 'sfdc_asset_company_assets';
    }

    public class Users {
        public final User AutomatedProcessUser {
            get {
                return this.usersByAlias.get(this.autoProcAlias);
            }
        }
        public final User QaUser {
            get {
                return this.usersByAlias.get(this.qaUserAlias);
            }
        }
        public final User IntUser {
            get {
                return this.usersByAlias.get(this.intUserAlias);
            }
        }
        public final User ServiceAgentUser {
            get {
                return this.usersByAlias.get(this.serviceAgentUserAlias);
            }
        }

        private final String autoProcAlias = 'autoproc';
        private final String qaUserAlias = 'qauser';
        private final String intUserAlias = 'intuser';
        private final String serviceAgentUserAlias = 'agent';
        private final Map<String, User> usersByAlias = new Map<String, User>();

        private Users() {
            for (User userItem : [
                SELECT Id, Name, Profile.Name, IsActive, Alias
                FROM User
                WHERE
                    Alias IN :new List<String>{
                        this.autoProcAlias,
                        this.qaUserAlias,
                        this.intUserAlias,
                        this.serviceAgentUserAlias
                    }
                LIMIT 10
            ]) {
                this.usersByAlias.put(userItem.Alias, userItem);
            }
        }
    }

    public class CustomNotificationsTypes {
        public final CustomNotificationType Minlopro {
            get {
                return this.typesByApiName.get(this.minloproApiName);
            }
        }

        private final String minloproApiName = 'Minlopro';
        private final Map<String, CustomNotificationType> typesByApiName = new Map<String, CustomNotificationType>();

        private CustomNotificationsTypes() {
            for (CustomNotificationType cnt : [
                SELECT Id, DeveloperName
                FROM CustomNotificationType
                WHERE DeveloperName IN :Lists.of(this.minloproApiName)
                LIMIT 10
            ]) {
                this.typesByApiName.put(cnt.DeveloperName, cnt);
            }
        }
    }

    public class BusinessHours {
        // Identifier name is reserved: Default
        public Schema.BusinessHours Predefined {
            get {
                if (this.Predefined == null) {
                    this.Predefined = [
                        SELECT Id, Name, TimeZoneSidKey, IsDefault, IsActive
                        FROM BusinessHours
                        WHERE IsDefault = TRUE AND IsActive = TRUE
                        LIMIT 1
                    ][0];
                }
                return this.Predefined;
            }
            private set;
        }
    }

    public class Profiles {
        public Profile MinloproUser {
            get {
                return this.byName.get('Minlopro User');
            }
        }
        public Profile MinloproIntegrationApiOnly {
            get {
                return this.byName.get('Minlopro Integration API Only');
            }
        }
        public Profile SystemAdministrator {
            get {
                return this.byName.get('System Administrator');
            }
        }
        public Profile DigEx {
            get {
                return this.byName.get('DigEx Profile');
            }
        }
        public Profile DigExPartner {
            get {
                return this.byName.get('DigEx Partner');
            }
        }
        public Profile AnalyticsCloudIntegrationUser {
            get {
                return this.byName.get('Analytics Cloud Integration User');
            }
        }
        public Profile EinsteinAgentUser {
            get {
                return this.byName.get('Einstein Agent User');
            }
        }

        private final Map<String, Profile> byName = new Map<String, Profile>();

        private Profiles() {
            for (Profile p : [SELECT Id, Name, UserLicense.Name FROM Profile]) {
                this.byName.put(p.Name, p);
            }
        }
    }

    public class Roles {
        public UserRole DX_Admin {
            get {
                return this.byDeveloperName.get('DX_Admin');
            }
        }
        public UserRole DX_User {
            get {
                return this.byDeveloperName.get('DX_User');
            }
        }

        private final Map<String, UserRole> byDeveloperName = new Map<String, UserRole>();

        private Roles() {
            for (UserRole r : [SELECT Id, DeveloperName FROM UserRole]) {
                this.byDeveloperName.put(r.DeveloperName, r);
            }
        }
    }

    public class Groups {
        public Group OrgAdmins {
            get {
                return this.byDeveloperName.get('OrgAdmins');
            }
        }
        public Group OrgUsers {
            get {
                return this.byDeveloperName.get('OrgUsers');
            }
        }
        public Group LogsViewers {
            get {
                return this.byDeveloperName.get('LogsViewers');
            }
        }
        public Group HumanResources {
            get {
                return this.byDeveloperName.get('HumanResources');
            }
        }
        public Group CrmAnalyticsUsers {
            get {
                return this.byDeveloperName.get('CrmAnalyticsUsers');
            }
        }

        private final Map<String, Group> byDeveloperName = new Map<String, Group>();

        private Groups() {
            for (Group g : [SELECT Id, DeveloperName FROM Group]) {
                this.byDeveloperName.put(g.DeveloperName, g);
            }
        }
    }

    public class PermissionSets {
        // Covers both standalone Permission Sets and Permission Set Groups - PermissionSetService
        // resolves both uniformly by querying PermissionSet and reading PermissionSetGroupId, so a
        // PSG's row here is a PermissionSet too; callers use .Name with PermissionSetService.assign();
        public PermissionSet Minlopro_PSG_Admin {
            get {
                return this.byName.get('Minlopro_PSG_Admin');
            }
        }
        public PermissionSet Minlopro_PSG_InternalUser {
            get {
                return this.byName.get('Minlopro_PSG_InternalUser');
            }
        }
        public PermissionSet Minlopro_PSG_DigExUser {
            get {
                return this.byName.get('Minlopro_PSG_DigExUser');
            }
        }
        public PermissionSet MinloproIntegrationUser {
            get {
                return this.byName.get('MinloproIntegrationUser');
            }
        }
        public PermissionSet MinloproIntegrationUserExtended {
            get {
                return this.byName.get('MinloproIntegrationUserExtended');
            }
        }
        public PermissionSet Minlopro_DigExGuestUser {
            get {
                return this.byName.get('Minlopro_DigExGuestUser');
            }
        }
        public PermissionSet Minlopro_ForceComSite {
            get {
                return this.byName.get('Minlopro_ForceComSite');
            }
        }
        public PermissionSet EinsteinAnalyticsPlusAdmin {
            get {
                return this.byName.get('EinsteinAnalyticsPlusAdmin');
            }
        }
        public PermissionSet CrmAnalyticsAdmin {
            get {
                return this.byName.get('CrmAnalyticsAdmin');
            }
        }
        public PermissionSet CrmAnalyticsReadOnlyAccess {
            get {
                return this.byName.get('CrmAnalyticsReadOnlyAccess');
            }
        }
        public PermissionSet EinsteinAnalyticsPlusUser {
            get {
                return this.byName.get('EinsteinAnalyticsPlusUser');
            }
        }
        public PermissionSet Minlopro_EinsteinAgentLwcExplorerAccess {
            get {
                return this.byName.get('Minlopro_EinsteinAgentLwcExplorerAccess');
            }
        }
        public PermissionSet Minlopro_LwcExplorerAccessExtended {
            get {
                return this.byName.get('Minlopro_LwcExplorerAccessExtended');
            }
        }

        private final Map<String, PermissionSet> byName = new Map<String, PermissionSet>();

        private PermissionSets() {
            for (PermissionSet ps : [SELECT Id, Name FROM PermissionSet LIMIT 1000]) {
                this.byName.put(ps.Name, ps);
            }
        }
    }
}
