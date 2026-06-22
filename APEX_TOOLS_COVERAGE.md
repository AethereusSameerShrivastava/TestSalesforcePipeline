# Apex InvocableActions Coverage Report

Comparison of MCP Python tools (`app/mcp/tools/`) vs Apex InvocableMethod actions (`apex-actions/`).

---

## 1. Tools Available in Apex (33 Actions)

All 33 have a direct `*Action.cls` file and are wired into `SalesforceAdminAgent.agent`.

### Data & Queries
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `SoqlQueryAction` | `soql_query`, `execute_soql_query` | Execute raw SOQL, return JSON records |
| `GetRecordCountAction` | `get_record_count` | COUNT query with optional WHERE clause |
| `QueryWithRelatedRecordsAction` | `query_with_related_records` | Parent + child subquery in one call |

### Org Monitoring
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `GetOrgInfoAction` | `get_org_info` | Org ID, name, edition, instance URL |
| `GetCurrentUserInfoAction` | `get_current_user_info` | Logged-in user profile, email, ID |
| `GetOrgLimitsAction` | `get_org_limits` | Governor limit usage (SOQL, DML, CPU, heap) |
| `GetApiUsageStatsAction` | `get_api_usage_stats` | API call counts over N past days |
| `ListInstalledPackagesAction` | `list_installed_packages` | Managed package names, namespaces, licenses |

### Job Management
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `ListBatchJobsAction` | `list_batch_jobs` | List AsyncApexJob records by status |
| `GetBatchJobDetailsAction` | `get_batch_job_details` | Full details for one batch job by ID |
| `ListScheduledJobsAction` | `list_scheduled_jobs` | CronTrigger records with next fire time |
| `AbortBatchJobAction` | `abort_batch_job` | Stop a queued/running batch job |
| `DeleteScheduledJobAction` | `delete_scheduled_job` | Remove a CronTrigger record |
| `GetBulkJobStatusAction` | `get_bulk_job_status` | Quick status check for AsyncApexJob by ID |

### Developer Tools
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `GetDebugLogsAction` | `get_debug_logs` | List recent debug logs by user / count |
| `RunApexTestsAction` | `run_apex_tests` | Run test classes, return pass/fail counts |
| `ExecuteAnonymousApexAction` | `execute_anonymous_apex` | Execute anonymous Apex via Tooling API |
| `DiagnoseAndFixIssueAction` | `diagnose_and_fix_issue` | Diagnose trigger/flow/permission/validation issues |

### Schema Analysis
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `GetObjectMetadataAction` | `get_object_metadata` | Fields, types, labels, relationships for an object |
| `ListAllObjectsAction` | `list_all_objects` | All objects, optionally filtered by type |
| `AnalyzeObjectDependenciesAction` | `analyze_object_dependencies` | Lookup/MD references and triggers on an object |
| `FindUnusedFieldsAction` | `find_unused_fields` | Custom fields with no data in recent records |
| `GetFieldUsageStatsAction` | `get_field_usage_stats` | Population rate for all custom fields on an object |
| `AnalyzeFieldUsageAction` | `analyze_field_usage` | Deep analysis of a single field (type, picklist, rate) |
| `TestFieldAnalysisAction` | `test_field_analysis` | Validate a field exists, return type/length/picklist |
| `GenerateObjectDiagramAction` | `generate_object_diagram` | ASCII relationship diagram for an object |
| `ExportSchemaToJsonAction` | `export_schema_to_json` | Full schema export as structured JSON |

### Bulk Operations
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `BulkOperationAction` | `bulk_operation`, `bulk_insert/update/delete_records` | Insert, update, delete, upsert via DML |

### Metadata & Security
| Apex Class | MCP Equivalent | Description |
|---|---|---|
| `ListMetadataAction` | `list_metadata` | List ApexClass, Flow, PermissionSet, etc. |
| `FetchMetadataAction` | `fetch_metadata` | Fetch body/details of a single metadata item |
| `ManageUserPermissionsAction` | `manage_user_permissions` | Get/assign/remove permission sets for a user |
| `CompareProfilesAction` | `compare_profiles` | Side-by-side object permission diff for 2 profiles |
| `ComparePermissionSetsAction` | `compare_permission_sets` | Side-by-side object permission diff for 2 perm sets |

---

## 2. Tools NOT Available in Apex (and Why)

### 2A. Blocked by Platform Constraints

These cannot exist as Apex InvocableMethods because the underlying APIs are unavailable inside the Salesforce runtime.

| MCP Tool | Why Not Possible in Apex |
|---|---|
| `create_apex_class` | Tooling API creates ApexClass — requires HTTP self-callout or external server. Native `Metadata` namespace does not support ApexClass type. |
| `upsert_apex_class` | Same as above. |
| `fetch_apex_class` | Tooling API read. Could be done via self-callout but no native Apex equivalent. |
| `create_apex_trigger` | Same as ApexClass — Tooling API only. |
| `upsert_apex_trigger` | Same. |
| `fetch_apex_trigger` | Same. |
| `create_lwc_component` | LWC bundles (HTML + JS + CSS + meta) require Tooling API + multiple file uploads. No native Apex path. |
| `upsert_lwc_component` | Same. |
| `fetch_lwc_component` | Same. |
| `create_aura_component` | Aura bundles require Tooling API. Same constraint. |
| `upsert_aura_component` | Same. |
| `fetch_aura_component` | Same. |
| `create_flow` / `upsert_flow` | Flow XML deployment requires Metadata API SOAP. Cannot be done from native Apex without callout. |
| `deploy_metadata` | Full metadata deploy (ZIP) is an async Metadata API SOAP operation. Not available natively. |
| `get_metadata_deploy_status` | Reads async deploy job status from Metadata API. Requires callout. |

### 2B. Auth / Session Management (Only MCP Needs These)

Apex runs inside the org session — no login/logout concept. These only exist for the external Python MCP server.

| MCP Tool | Why Not in Apex |
|---|---|
| `salesforce_production_login` | Apex is already authenticated inside the org. No login needed. |
| `salesforce_sandbox_login` | Same. |
| `salesforce_custom_login` | Same. |
| `salesforce_logout` | Not applicable inside org session. |
| `salesforce_auth_status` | Not applicable — org context is always authenticated. |
| `salesforce_login_username_password` | Password-based OAuth only needed from external clients. |
| `refresh_salesforce_token` | Token refresh handled by Salesforce platform transparently. |

### 2C. Multi-Org Operations (Not Possible in Single Org Context)

Apex runs in one org at a time. Cross-org comparison requires external state management.

| MCP Tool | Why Not in Apex |
|---|---|
| `list_connected_orgs` | MCP maintains a multi-org connection pool. Apex has no concept of connected orgs. |
| `switch_active_org` | Context switching between orgs is an external-server concept. |
| `compare_metadata_between_orgs` | Requires querying two different orgs simultaneously — impossible from within one org. |
| `compare_object_schemas` | Same — cross-org schema diff requires two org connections. |
| `get_org_differences_summary` | Same. |
| `compare_org_object_counts` | Same. |

### 2D. AI / LLM-Dependent Tools

These call an LLM (the MCP server instructs Claude) to generate documents or explanations.

| MCP Tool | Why Not in Apex |
|---|---|
| `generate_brd_document` | Calls Claude to write a Business Requirements Document. No LLM access from Apex. |
| `generate_design_document` | Same — LLM-generated technical design doc. |
| `generate_test_document` | Same — LLM-generated test plan. |
| `generate_sf_object_documentation` | Same — LLM narrates the object schema as human-readable docs. |
| `build_soql_query` | LLM translates natural language → SOQL. Apex cannot invoke an LLM. |
| `explain_soql_query` | LLM explains what a SOQL query does. Same constraint. |

### 2E. Could Be Added But Are Not Yet

These are technically feasible as Apex InvocableActions but just haven't been built.

| MCP Tool | Gap | Feasibility |
|---|---|---|
| `get_debug_log_body` | Returns full body of a specific log by ID | Easy — one SOQL on `ApexLog` |
| `get_apex_test_coverage` | Returns test coverage % per class | Easy — SOQL on `ApexCodeCoverage` |
| `list_apex_test_classes` | Lists all `@isTest` classes in org | Easy — SOQL on `ApexClass` with body filter |
| `get_object_fields` | Fields for an object filtered by type (required/picklist/etc.) | Easy — `Schema.describeSObjectResult` |
| `get_field_relationships` | Lookup and MD relationships on an object | Easy — `Schema.DescribeFieldResult` |
| `salesforce_health_check` | Connectivity check + basic org vitals | Easy — wrap `GetOrgInfoAction` + `GetOrgLimitsAction` |
| `list_available_profiles` | All profiles in org | Easy — SOQL on `Profile` |
| `list_available_permission_sets` | All permission sets in org | Easy — SOQL on `PermissionSet` |
| `list_user_permissions` | All permission set assignments for a user | Easy — SOQL on `PermissionSetAssignment` |
| `change_user_profile` | Update user's profile | Medium — DML update on `User` record |
| `assign_permission_set` | Assign one permission set to one user | Medium — insert `PermissionSetAssignment` |
| `remove_permission_set` | Remove one permission set from one user | Medium — delete `PermissionSetAssignment` |
| `export_data_to_csv` | Export SOQL results as CSV string | Medium — string formatting of query results |
| `backup_object_records` | Query all records + serialize as JSON | Medium — paginated SOQL |
| `compare_object_field_counts` | Count fields per object, compare two objects | Easy — `Schema.describeSObjectResult` |
| `find_similar_fields_across_objects` | Fields with same label or API name on multiple objects | Medium — cross-object Schema describe |
| `compare_page_layouts` | Compare two page layouts | Hard — requires Tooling API or Metadata API |

---

## 3. Recommended Additions to Apex Actions

Priority additions that are easy to implement and add real value to the Agentforce agent:

### High Priority (easy, high value)

| New Apex Class | What It Does | Approach |
|---|---|---|
| `GetDebugLogBodyAction` | Fetch full body of a specific debug log | SOQL on `ApexLog` + `Body` field via Tooling API |
| `GetApexTestCoverageAction` | Test coverage % per class or org-wide | SOQL on `ApexCodeCoverage` / `ApexCodeCoverageAggregate` |
| `ListApexTestClassesAction` | List all `@isTest` Apex classes | SOQL on `ApexClass WHERE Body LIKE '%@isTest%'` |
| `ListProfilesAction` | List all profiles in org | SOQL on `Profile` |
| `ListPermissionSetsAction` | List all permission sets | SOQL on `PermissionSet WHERE IsOwnedByProfile = false` |
| `GetUserPermissionsAction` | All perm set assignments for a user | SOQL on `PermissionSetAssignment` |
| `GetObjectFieldsAction` | Fields on an object filtered by type | `Schema.describeSObjectResult().getMap()` |

### Medium Priority (moderate effort, valuable for schema builder agent)

| New Apex Class | What It Does | Approach |
|---|---|---|
| `CreateCustomFieldAction` | Create a custom field natively | `Metadata.CustomField` + `Metadata.Operations.enqueueDeployment` |
| `CreateCustomObjectAction` | Create a custom object natively | `Metadata.CustomObject` + `Metadata.Operations.enqueueDeployment` |
| `CreateCustomLabelAction` | Create a custom label natively | `Metadata.CustomLabel` + `Metadata.Operations.enqueueDeployment` |
| `AssignPermissionSetAction` | Assign a perm set to a user | DML insert on `PermissionSetAssignment` |
| `RemovePermissionSetAction` | Remove a perm set from a user | DML delete on `PermissionSetAssignment` |
| `ExportObjectToCsvAction` | SOQL results serialized as CSV | String builder over query results |
| `GetFieldRelationshipsAction` | Lookup/MD relationships on an object | `Schema.DescribeFieldResult.getReferenceTo()` |

### Low Priority (complex, niche)

| New Apex Class | What It Does | Approach |
|---|---|---|
| `CreateApexClassAction` | Create an Apex class | Tooling API self-callout (`callout=true` + Named Credential) |
| `CreateApexTriggerAction` | Create an Apex trigger | Tooling API self-callout |
| `ComparePageLayoutsAction` | Compare two page layout definitions | Tooling API self-callout to read `Layout` metadata |

---

## 4. Architecture Constraints Summary

| Constraint | Impact |
|---|---|
| No Metadata API from native Apex | Cannot create ApexClass, ApexTrigger, LWC, Aura, Flow without HTTP callout |
| No Tooling API from native Apex | Same — requires self-callout with Named Credential |
| `Metadata` namespace (native) | Supports CustomObject, CustomField, CustomLabel, CustomMetadata — no callout needed |
| Single org context | No cross-org comparisons |
| No LLM access from Apex | No document generation, no NL→SOQL translation |
| `enqueueDeployment` is async | Metadata creates are queued — agent gets "queued" status, not instant confirmation |
| 60s callout timeout | Self-callout Tooling API operations must complete within 1 minute |
