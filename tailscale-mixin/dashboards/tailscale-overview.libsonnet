local mixinUtils = import 'github.com/adinhodovic/mixin-utils/utils.libsonnet';
local g = import 'github.com/grafana/grafonnet/gen/grafonnet-latest/main.libsonnet';
local dashboardUtil = import 'util.libsonnet';

local dashboard = g.dashboard;
local row = g.panel.row;
local grid = g.util.grid;

local statPanel = g.panel.stat;
local table = g.panel.table;

// Table
local tbStandardOptions = table.standardOptions;
local tbQueryOptions = table.queryOptions;
local tbOptions = table.options;
local tbOverride = tbStandardOptions.override;

{
  local dashboardName = 'tailscale-overview',
  grafanaDashboards+:: {
    ['%s.json' % dashboardName]:

      local defaultVariables = dashboardUtil.variables($._config);

      local variables = [
        defaultVariables.datasource,
        defaultVariables.clusterTailscale,
        defaultVariables.namespaceTailscale,
        defaultVariables.jobTailscale,
        defaultVariables.tailnet,
      ];

      local defaultFilters = dashboardUtil.filters($._config);
      local statBoolMappings = [
        statPanel.standardOptions.mapping.ValueMap.withType() +
        statPanel.standardOptions.mapping.ValueMap.withOptions({
          '0': { text: 'No', color: 'red' },
          '1': { text: 'Yes', color: 'green' },
        }),
      ];
      local tableBoolMappings = [
        tbStandardOptions.mapping.ValueMap.withType() +
        tbStandardOptions.mapping.ValueMap.withOptions({
          '0': { text: 'No' },
          '1': { text: 'Yes' },
        }),
      ];
      local queries = {

        tailnetSettingsInfo: |||
          tailscale_tailnet_settings_info{
            %(tailnet)s
          }
        ||| % defaultFilters,

        usersTotal: |||
          sum(
            tailscale_users_info{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        devicesTotal: |||
          sum(
            tailscale_devices_info{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        devicesOnlineTotal: |||
          sum(
            tailscale_devices_online{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        keysTotal: |||
          sum(
            tailscale_keys_info{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        nameserversTotal: |||
          sum(
            tailscale_dns_nameservers_info{
              %(tailnet)s
            }
          ) by (nameserver)
        ||| % defaultFilters,

        magicDnsEnabled: |||
          sum(
            tailscale_dns_magic_dns{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        devicesByOs: |||
          count(
            tailscale_devices_info{
              %(tailnet)s
            }
          ) by (os)
        ||| % defaultFilters,

        devicesByVersion: |||
          count(
            tailscale_devices_info{
              %(tailnet)s
            }
          ) by (client_version)
        ||| % defaultFilters,

        devicesUpdateAvailable: |||
          count(
            tailscale_devices_update_available{
              %(tailnet)s
            } == 1
          )
        ||| % defaultFilters,

        devicesUpdateNotAvailable: |||
          count(
            tailscale_devices_update_available{
              %(tailnet)s
            } == 0
          )
        ||| % defaultFilters,

        devicesAuthorized: |||
          count(
            tailscale_devices_authorized{
              %(tailnet)s
            } == 1
          )
        ||| % defaultFilters,

        devicesNotAuthorized: |||
          count(
            tailscale_devices_authorized{
              %(tailnet)s
            } == 0
          )
        ||| % defaultFilters,

        devicesInfo: |||
          tailscale_devices_info{
            %(tailnet)s
          }
        ||| % defaultFilters,

        devicesLastSeen: |||
          time() -
          max(
            tailscale_devices_last_seen_timestamp{
              %(tailnet)s
            }
          ) by (name, id, client_version)
        ||| % defaultFilters,

        devicesUpdateAvailableByNameId: |||
          sum(
            tailscale_devices_update_available{
              %(tailnet)s
            }
          ) by (name, id)
          == 1
        ||| % defaultFilters,

        devicesCreated: |||
          min(
            tailscale_devices_created_timestamp{
              %(tailnet)s
            } * 1000
          ) by (name, id)
        ||| % defaultFilters,

        devicesExpires: |||
          min(
            tailscale_devices_expires_timestamp{
              %(tailnet)s
            } * 1000
          ) by (name, id)
        ||| % defaultFilters,

        devicesAuthorizedByNameId: |||
          sum(
            tailscale_devices_authorized{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesUnauthorizedByNameId: |||
          1
          -
          sum(
            tailscale_devices_authorized{
              %(tailnet)s
            }
          ) by (name, id)
          > 0
        ||| % defaultFilters,

        devicesBlocksIncoming: |||
          sum(
            tailscale_devices_blocks_incoming{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesEphemeral: |||
          sum(
            tailscale_devices_ephemeral{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesSSHEnabled: |||
          sum(
            tailscale_devices_ssh_enabled{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesTailnetLockError: |||
          sum(
            tailscale_devices_tailnet_lock_error{
              %(tailnet)s
            }
          ) by (name, id)
          > 0
        ||| % defaultFilters,

        devicesRoutesEnabled: |||
          sum(
            tailscale_devices_routes_enabled{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesRoutesAdvertised: |||
          sum(
            tailscale_devices_routes_advertised{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesUnapprovedRoutes: |||
          sum(
            tailscale_devices_routes_advertised{
              %(tailnet)s
            }
          ) by (name, id)
          -
          sum(
            tailscale_devices_routes_enabled{
              %(tailnet)s
            }
          ) by (name, id)
          > 0
        ||| % defaultFilters,

        devicesKeyExpiryDisabled: |||
          sum(
            tailscale_devices_key_expiry_disabled{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,

        devicesExternal: |||
          sum(
            tailscale_devices_external{
              %(tailnet)s
            }
          ) by (name, id)
        ||| % defaultFilters,


        usersByRole: |||
          count(
            tailscale_users_info{
              %(tailnet)s
            }
          ) by (role)
        ||| % defaultFilters,

        usersByStatus: |||
          count(
            tailscale_users_info{
              %(tailnet)s
            }
          ) by (status)
        ||| % defaultFilters,

        usersByType: |||
          count(
            tailscale_users_info{
              %(tailnet)s
            }
          ) by (type)
        ||| % defaultFilters,

        usersLoggedIn: |||
          count(
            tailscale_users_currently_logged_in{
              %(tailnet)s
            } == 1
          )
        ||| % defaultFilters,

        usersLoggedOut: |||
          count(
            tailscale_users_currently_logged_in{
              %(tailnet)s
            } == 0
          )
        ||| % defaultFilters,

        usersInfo: |||
          tailscale_users_info{
            %(tailnet)s
          }
        ||| % defaultFilters,

        usersCreated: |||
          min(
            tailscale_users_created_timestamp{
              %(tailnet)s
            } * 1000
          ) by (name, id)
        ||| % defaultFilters,

        usersLastSeen: |||
          max(
            tailscale_users_last_seen_timestamp{
              %(tailnet)s
            } * 1000
          ) by (name, id)
        ||| % defaultFilters,

        servicesInfo: |||
          sum by (name, comment, tags, service_type) (
            tailscale_services_info{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        servicesAddresses: |||
          sum by (name) (
            tailscale_services_address{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        servicesPorts: |||
          sum by (name) (
            tailscale_services_port{
              %(tailnet)s
            }
          )
        ||| % defaultFilters,

        // Keys
        keysInfo: |||
          tailscale_keys_info{
            %(tailnet)s
          }
        ||| % defaultFilters,

        keysCreated: |||
          min(
            tailscale_keys_created_timestamp{
              %(tailnet)s
            } * 1000
          ) by (name, id, key_type, user_id)
        ||| % defaultFilters,

        keysExpires: |||
          min(
            tailscale_keys_expires_timestamp{
              %(tailnet)s
            } * 1000
          ) by (name, id, key_type, user_id)
        ||| % defaultFilters,
      };

      local panels = {
        tailnetSettingsInfoTable:
          mixinUtils.dashboards.tablePanel(
            'Tailnet Settings',
            'bool',
            queries.tailnetSettingsInfo,
            description='A table showing the current settings for the selected tailnet.',
            sortBy={ name: 'Tailnet', desc: true },
            transformations=[
              tbQueryOptions.transformation.withId(
                'merge'
              ),
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    tailnet: 'Tailnet',
                    acls_externally_managed_on: 'ACLs Externally Managed',
                    devices_approval_on: 'Devices Approval',
                    devices_auto_updates_on: 'Devices Auto Updates',
                    https_enabled: 'HTTPS',
                    network_flow_logging_on: 'Network Flow Logging',
                    posture_identity_collection_on: 'Posture Identity Collection',
                    regional_routing_on: 'Regional Routing',
                    users_approval_on: 'Users Approval',
                    users_role_allowed_to_join_external_tailnets: 'Users Role Allowed To Join External Tailnets',
                    Value: 'Up',
                  },
                  indexByName: {
                    tailnet: 0,
                    acls_externally_managed_on: 1,
                    devices_approval_on: 2,
                    devices_auto_updates_on: 3,
                    network_flow_logging_on: 4,
                    posture_identity_collection_on: 5,
                    regional_routing_on: 6,
                    users_approval_on: 7,
                    users_role_allowed_to_join_external_tailnets: 8,
                    https_enabled: 9,
                    Value: 10,
                  },
                  includeByName: {
                    tailnet: true,
                    acls_externally_managed_on: true,
                    devices_approval_on: true,
                    devices_auto_updates_on: true,
                    network_flow_logging_on: true,
                    posture_identity_collection_on: true,
                    regional_routing_on: true,
                    users_approval_on: true,
                    users_role_allowed_to_join_external_tailnets: true,
                    https_enabled: true,
                    Value: true,
                  },
                }
              ),
            ],
          ) +
          tbOptions.footer.withShow(false) +
          tbOptions.footer.withEnablePagination(false),

        usersTotalStat:
          mixinUtils.dashboards.statPanel(
            'Users',
            'short',
            queries.usersTotal,
            description='The total number of users in the selected tailnet.',
          ),

        devicesTotalStat:
          mixinUtils.dashboards.statPanel(
            'Devices',
            'short',
            queries.devicesTotal,
            description='The total number of devices in the selected tailnet.',
          ),

        devicesOnlineTotalStat:
          mixinUtils.dashboards.statPanel(
            'Devices Logged In',
            'short',
            queries.devicesOnlineTotal,
            description='The total number of devices that are currently online in the selected tailnet.',
          ),

        keysTotalStat:
          mixinUtils.dashboards.statPanel(
            'Keys',
            'short',
            queries.keysTotal,
            description='The total number of keys in the selected tailnet.',
          ),

        nameserversTotalTable:
          mixinUtils.dashboards.tablePanel(
            'Nameservers',
            'string',
            queries.nameserversTotal,
            description='A table showing the nameservers configured for the selected tailnet.',
            sortBy={ name: 'Nameserver', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    nameserver: 'Nameserver',
                  },
                  indexByName: {
                    nameserver: 0,
                    Value: 1,
                  },
                  includeByName: {
                    nameserver: true,
                  },
                }
              ),
            ],
          ) +
          tbOptions.footer.withShow(false) +
          tbOptions.footer.withEnablePagination(false) +
          tbOptions.withShowHeader(false),

        magicDnsEnabledStat:
          mixinUtils.dashboards.statPanel(
            'Magic DNS Enabled',
            'bool',
            queries.magicDnsEnabled,
            description='Whether Magic DNS is enabled for the selected tailnet.',
            mappings=statBoolMappings,
          ),

        // Devices
        devicesByOsPieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Devices by OS',
            'short',
            queries.devicesByOs,
            '{{ os }}',
            description='A pie chart showing the distribution of devices by operating system in the selected tailnet.',
          ),

        devicesByVersionPieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Devices by Version',
            'short',
            queries.devicesByVersion,
            '{{ client_version }}',
            description='A pie chart showing the distribution of devices by Tailscale client version in the selected tailnet.',
          ),

        devicesUpdateAvailablePieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Devices with Update Available',
            'short',
            [
              {
                expr: queries.devicesUpdateAvailable,
                legend: 'Update Available',
              },
              {
                expr: queries.devicesUpdateNotAvailable,
                legend: 'No Update Available',
              },
            ],
            description='The total number of devices that have an update available in the selected tailnet.',
          ),

        devicesAuthorizedPieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Authorized Devices',
            'short',
            [
              {
                expr: queries.devicesAuthorized,
                legend: 'Authorized',
              },
              {
                expr: queries.devicesNotAuthorized,
                legend: 'Not Authorized',
              },
            ],
            description='The total number of devices that are authorized to access the tailnet.',
          ),

        devicesInfoTable:
          mixinUtils.dashboards.tablePanel(
            'Devices',
            'string',
            queries.devicesInfo,
            description='A table showing all devices in the selected tailnet.',
            sortBy={ name: 'Name', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    name: 'Name',
                    user: 'User',
                    os: 'OS',
                    client_version: 'Client Version',
                    hostname: 'Host Name',
                    tailscale_ip: 'Tailscale IP',
                    tailscale_ipv6: 'Tailscale IPv6',
                    id: 'ID',
                    node_key: 'Node Key',
                  },
                  indexByName: {
                    id: 0,
                    name: 1,
                    user: 2,
                    os: 3,
                    client_version: 4,
                    hostname: 5,
                    tailscale_ip: 6,
                    tailscale_ipv6: 7,
                    node_key: 8,
                  },
                  includeByName: {
                    id: true,
                    name: true,
                    user: true,
                    os: true,
                    client_version: true,
                    hostname: true,
                    tailscale_ip: true,
                    tailscale_ipv6: true,
                    node_key: true,
                  },
                }
              ),
            ],
          ),

        devicesUpdateAvailableTimeSeries:
          mixinUtils.dashboards.timeSeriesPanel(
            'Update Available',
            'bool',
            queries.devicesUpdateAvailableByNameId,
            '{{name}}',
            description='A timeseries panel showing devices that have an update available.',
          ),

        devicesLastSeenTimeSeries:
          mixinUtils.dashboards.timeSeriesPanel(
            'Time Since Last Seen',
            's',
            queries.devicesLastSeen,
            '{{name}}',
            description='A timeseries panel showing the last time a device was seen.',
          ),

        devicesSettingsInfoTable:
          mixinUtils.dashboards.tablePanel(
            'Devices Settings',
            'bool',
            [
              {
                expr: queries.devicesCreated,
              },
              {
                expr: queries.devicesExpires,
              },
              {
                expr: queries.devicesAuthorizedByNameId,
              },
              {
                expr: queries.devicesBlocksIncoming,
              },
              {
                expr: queries.devicesRoutesEnabled,
              },
              {
                expr: queries.devicesRoutesAdvertised,
              },
              {
                expr: queries.devicesKeyExpiryDisabled,
              },
              {
                expr: queries.devicesExternal,
              },
              {
                expr: queries.devicesEphemeral,
              },
              {
                expr: queries.devicesSSHEnabled,
              },
            ],
            description='A table showing all devices in the selected tailnet.',
            sortBy={ name: 'Name', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId(
                'merge'
              ),
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    name: 'Name',
                    id: 'ID',
                    'Value #A': 'Created',
                    'Value #B': 'Expires',
                    'Value #C': 'Authorized',
                    'Value #D': 'Blocks Incoming',
                    'Value #E': 'Routes Enabled',
                    'Value #F': 'Routes Advertised',
                    'Value #G': 'Key Expiry Disabled',
                    'Value #H': 'External',
                    'Value #I': 'Ephemeral',
                    'Value #J': 'SSH Enabled',
                  },
                  indexByName: {
                    id: 0,
                    name: 1,
                    'Value #A': 2,
                    'Value #B': 3,
                    'Value #C': 4,
                    'Value #D': 5,
                    'Value #E': 6,
                    'Value #F': 7,
                    'Value #G': 8,
                    'Value #H': 9,
                    'Value #I': 10,
                    'Value #J': 11,
                  },
                  includeByName: {
                    id: true,
                    name: true,
                    'Value #A': true,
                    'Value #B': true,
                    'Value #C': true,
                    'Value #D': true,
                    'Value #E': true,
                    'Value #F': true,
                    'Value #G': true,
                    'Value #H': true,
                    'Value #I': true,
                    'Value #J': true,
                  },
                }
              ),
            ],
            overrides=[
              tbOverride.byName.new('Created') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('dateTimeAsIso')
              ),
              tbOverride.byName.new('Expires') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('dateTimeAsIso')
              ),
              tbOverride.byName.new('ID') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('string')
              ),
              tbOverride.byName.new('Authorized') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('Blocks Incoming') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('Routes Enabled') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('short')
              ),
              tbOverride.byName.new('Routes Advertised') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('short')
              ),
              tbOverride.byName.new('Key Expiry Disabled') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('External') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('Ephemeral') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('SSH Enabled') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
            ]
          ),

        devicesRequiringAttentionTable:
          mixinUtils.dashboards.tablePanel(
            'Devices Requiring Attention',
            'short',
            [
              {
                expr: queries.devicesUpdateAvailableByNameId,
              },
              {
                expr: queries.devicesUnauthorizedByNameId,
              },
              {
                expr: queries.devicesUnapprovedRoutes,
              },
              {
                expr: queries.devicesTailnetLockError,
              },
            ],
            description='Devices with operational follow-up items: available client updates, missing authorization, advertised routes that are not enabled, or Tailnet Lock errors.',
            sortBy={ name: 'Name', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId('merge'),
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    name: 'Name',
                    id: 'ID',
                    'Value #A': 'Update Available',
                    'Value #B': 'Unauthorized',
                    'Value #C': 'Unapproved Routes',
                    'Value #D': 'Tailnet Lock Error',
                  },
                  indexByName: {
                    id: 0,
                    name: 1,
                    'Value #A': 2,
                    'Value #B': 3,
                    'Value #C': 4,
                    'Value #D': 5,
                  },
                  includeByName: {
                    id: true,
                    name: true,
                    'Value #A': true,
                    'Value #B': true,
                    'Value #C': true,
                    'Value #D': true,
                  },
                }
              ),
            ],
            overrides=[
              tbOverride.byName.new('ID') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('string')
              ),
              tbOverride.byName.new('Update Available') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('Unauthorized') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
              tbOverride.byName.new('Tailnet Lock Error') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withMappings(tableBoolMappings)
              ),
            ]
          ),

        // Users
        usersByRolePieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Users by Role',
            'short',
            queries.usersByRole,
            '{{ role }}',
            description='A pie chart showing the distribution of users by role in the selected tailnet.',
          ),

        usersByStatusPieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Users by Status',
            'short',
            queries.usersByStatus,
            '{{ status }}',
            description='A pie chart showing the distribution of users by status in the selected tailnet.',
          ),

        usersByTypePieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Users by Type',
            'short',
            queries.usersByType,
            '{{ type }}',
            description='A pie chart showing the distribution of users by type in the selected tailnet.',
          ),

        usersLoggedInPieChart:
          mixinUtils.dashboards.pieChartPanel(
            'Users Logged In',
            'short',
            [
              {
                expr: queries.usersLoggedIn,
                legend: 'Logged In',
              },
              {
                expr: queries.usersLoggedOut,
                legend: 'Logged Out',
              },
            ],
            description='The total number of users that are currently logged in to the selected tailnet.',
          ),

        usersInfoTable:
          mixinUtils.dashboards.tablePanel(
            'Users',
            'short',
            [
              {
                expr: queries.usersInfo,
              },
              {
                expr: queries.usersCreated,
              },
              {
                expr: queries.usersLastSeen,
              },
            ],
            description='A table showing all users in the selected tailnet.',
            sortBy={ name: 'Login Name', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId(
                'merge'
              ),
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    login_name: 'Login Name',
                    display_name: 'Display Name',
                    id: 'ID',
                    'Value #B': 'Created',
                    'Value #C': 'Last Seen',
                    role: 'Role',
                    status: 'Status',
                    type: 'Type',
                  },
                  indexByName: {
                    id: 0,
                    login_name: 1,
                    display_name: 2,
                    'Value #B': 3,
                    'Value #C': 4,
                    role: 5,
                    status: 6,
                    type: 7,
                  },
                  includeByName: {
                    id: true,
                    login_name: true,
                    display_name: true,
                    'Value #B': true,
                    'Value #C': true,
                    role: true,
                    status: true,
                    type: true,
                  },
                }
              ),
            ],
            overrides=[
              tbOverride.byName.new('ID') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('string')
              ),
              tbOverride.byName.new('Created') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('dateTimeAsIso')
              ),
              tbOverride.byName.new('Last Seen') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('dateTimeAsIso')
              ),
            ]
          ),

        servicesInfoTable:
          mixinUtils.dashboards.tablePanel(
            'Services',
            'short',
            [
              {
                expr: queries.servicesInfo,
              },
              {
                expr: queries.servicesAddresses,
              },
              {
                expr: queries.servicesPorts,
              },
            ],
            description='A table showing Tailscale Services and their advertised address and port counts.',
            sortBy={ name: 'Service', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId('merge'),
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    name: 'Service',
                    comment: 'Comment',
                    tags: 'Tags',
                    service_type: 'Type',
                    'Value #B': 'Addresses',
                    'Value #C': 'Ports',
                  },
                  indexByName: {
                    name: 0,
                    comment: 1,
                    tags: 2,
                    service_type: 3,
                    'Value #B': 4,
                    'Value #C': 5,
                  },
                  includeByName: {
                    name: true,
                    comment: true,
                    tags: true,
                    service_type: true,
                    'Value #B': true,
                    'Value #C': true,
                  },
                }
              ),
            ],
          ),

        // Keys
        keysInfoTable:
          mixinUtils.dashboards.tablePanel(
            'Keys',
            'string',
            [
              {
                expr: queries.keysInfo,
              },
              {
                expr: queries.keysCreated,
              },
              {
                expr: queries.keysExpires,
              },
            ],
            description='A table showing all keys in the selected tailnet.',
            sortBy={ name: 'Name', desc: false },
            transformations=[
              tbQueryOptions.transformation.withId(
                'merge'
              ),
              tbQueryOptions.transformation.withId(
                'organize'
              ) +
              tbQueryOptions.transformation.withOptions(
                {
                  renameByName: {
                    id: 'ID',
                    'Value #B': 'Created',
                    'Value #C': 'Expires',
                    user_id: 'User ID',
                    key_type: 'Key Type',
                  },
                  indexByName: {
                    id: 0,
                    name: 1,
                    user_id: 2,
                    key_type: 3,
                    'Value #B': 4,
                    'Value #C': 5,
                  },
                  includeByName: {
                    id: true,
                    name: true,
                    user_id: true,
                    key_type: true,
                    'Value #B': true,
                    'Value #C': true,
                  },
                }
              ),
            ],
            overrides=[
              tbOverride.byName.new('Created') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('dateTimeAsIso')
              ),
              tbOverride.byName.new('Expires') +
              tbOverride.byName.withPropertiesFromOptions(
                tbStandardOptions.withUnit('dateTimeAsIso')
              ),
            ],
          ),
      };

      local rows =
        [
          row.new('Summary') +
          row.gridPos.withX(0) +
          row.gridPos.withY(0) +
          row.gridPos.withW(24) +
          row.gridPos.withH(1),
        ] +
        grid.wrapPanels(
          [
            panels.usersTotalStat,
            panels.devicesTotalStat,
            panels.devicesOnlineTotalStat,
            panels.keysTotalStat,
            panels.nameserversTotalTable,
            panels.magicDnsEnabledStat,
          ],
          panelWidth=4,
          panelHeight=4,
          startY=1,
        ) +
        grid.wrapPanels(
          [
            panels.tailnetSettingsInfoTable,
          ],
          panelWidth=24,
          panelHeight=5,
          startY=5,
        ) +
        [
          row.new('Devices') +
          row.gridPos.withX(0) +
          row.gridPos.withY(10) +
          row.gridPos.withW(24) +
          row.gridPos.withH(1),
        ] +
        grid.wrapPanels(
          [
            panels.devicesByOsPieChart,
            panels.devicesByVersionPieChart,
            panels.devicesUpdateAvailablePieChart,
            panels.devicesAuthorizedPieChart,
          ],
          panelWidth=6,
          panelHeight=5,
          startY=11,
        ) +
        grid.wrapPanels(
          [
            panels.devicesInfoTable,
          ],
          panelWidth=24,
          panelHeight=10,
          startY=16
        ) +
        grid.wrapPanels(
          [
            panels.devicesSettingsInfoTable,
          ],
          panelWidth=24,
          panelHeight=10,
          startY=26,
        ) +
        grid.wrapPanels(
          [
            panels.devicesRequiringAttentionTable,
          ],
          panelWidth=24,
          panelHeight=8,
          startY=36,
        ) +
        grid.wrapPanels(
          [
            panels.devicesUpdateAvailableTimeSeries,
            panels.devicesLastSeenTimeSeries,
          ],
          panelWidth=12,
          panelHeight=8,
          startY=44,
        ) +
        [
          row.new('Users') +
          row.gridPos.withX(0) +
          row.gridPos.withY(52) +
          row.gridPos.withW(24) +
          row.gridPos.withH(1),
        ] +
        grid.wrapPanels(
          [
            panels.usersByRolePieChart,
            panels.usersByStatusPieChart,
            panels.usersByTypePieChart,
            panels.usersLoggedInPieChart,
          ],
          panelWidth=6,
          panelHeight=5,
          startY=53,
        ) +
        grid.wrapPanels(
          [
            panels.usersInfoTable,
          ],
          panelWidth=24,
          panelHeight=10,
          startY=58,
        ) +
        [
          row.new('Keys') +
          row.gridPos.withX(0) +
          row.gridPos.withY(68) +
          row.gridPos.withW(24) +
          row.gridPos.withH(1),
        ] +
        grid.wrapPanels(
          [
            panels.keysInfoTable,
          ],
          panelWidth=24,
          panelHeight=10,
          startY=69,
        ) +
        [
          row.new('Services') +
          row.gridPos.withX(0) +
          row.gridPos.withY(79) +
          row.gridPos.withW(24) +
          row.gridPos.withH(1),
        ] +
        grid.wrapPanels(
          [
            panels.servicesInfoTable,
          ],
          panelWidth=24,
          panelHeight=10,
          startY=80,
        );

      mixinUtils.dashboards.bypassDashboardValidation +
      dashboard.new(
        'Tailscale / Overview',
      ) +
      dashboard.withDescription('An overview of Tailscale API metrics including tailnet settings, devices (OS, version, authorization, routes), users (role, status, login state), auth keys, and Services. %s' % mixinUtils.dashboards.dashboardDescriptionLink('tailscale-mixin', 'https://github.com/adinhodovic/tailscale-exporter/tree/main/tailscale-mixin')) +
      dashboard.withUid($._config.dashboardIds[dashboardName]) +
      dashboard.withTags($._config.tags) +
      dashboard.withTimezone('utc') +
      dashboard.withEditable(false) +
      dashboard.time.withFrom('now-24h') +
      dashboard.time.withTo('now') +
      dashboard.withVariables(variables) +
      dashboard.withLinks(
        mixinUtils.dashboards.dashboardLinks('Tailscale', $._config, dropdown=true)
      ) +
      dashboard.withPanels(
        rows
      ) +
      dashboard.withAnnotations(
        mixinUtils.dashboards.annotations($._config, defaultFilters)
      ),
  },
}
